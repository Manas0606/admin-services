#!/usr/bin/env bash
# Oracle 26ai fresh installation. Existing schemas are never dropped automatically.
set -euo pipefail
umask 077
properties_file="${1:?Usage: bash deploy.sh deploy.properties}"
if [[ ! -f "$properties_file" ]]; then
    echo "Property file not found: $properties_file" >&2
    exit 1
fi
while IFS='=' read -r key value || [[ -n "$key" ]]; do
    value=${value%$'\r'}
    case "$key" in
        DB_SERVERIP|DB_PORT|SU_USER|DEFAULT_DB_NAME|MOSIP_DB_NAME|DML_FLAG)
            printf -v "$key" '%s' "$value" ;;
    esac
done < "$properties_file"

: "${DB_SERVERIP:?Provide DB_SERVERIP}" "${DB_PORT:?Provide DB_PORT}" "${SU_USER:?Provide SU_USER}" "${DEFAULT_DB_NAME:?Provide the Oracle PDB service name}"
[[ "$SU_USER" == SYSTEM ]] || { echo "Use SYSTEM in the target PDB." >&2; exit 1; }
[[ "$DB_SERVERIP" =~ ^[A-Za-z0-9._-]+$ && "$DB_PORT" =~ ^[0-9]+$ && "$DEFAULT_DB_NAME" =~ ^[A-Za-z0-9._-]+$ ]] || { echo "Invalid Oracle connection properties." >&2; exit 1; }
[[ "${DML_FLAG:-1}" =~ ^[01]$ ]] || { echo "DML_FLAG must be 0 or 1." >&2; exit 1; }
command -v sqlplus >/dev/null || { echo "Oracle SQL*Plus is required." >&2; exit 1; }

# Read passwords from environment variables or hidden terminal prompts.
for key in SU_USER_PWD SCHEMA_PWD DBUSER_PWD; do
    if [[ -z "${!key:-}" ]]; then
        read -r -s -p "Enter $key: " "$key"
        echo
    fi
    value=${!key}
    if [[ -z "$value" || "$value" == *'"'* || "$value" == *'&'* || "$value" == *$'\n'* || "$value" == *$'\r'* ]]; then
        echo "Invalid password for SQL*Plus script: $key" >&2
        exit 1
    fi
done

cd "$(dirname "${BASH_SOURCE[0]}")"
if [[ "${DML_FLAG:-1}" == 1 ]]; then
    command -v sqlldr >/dev/null || { echo "Oracle SQL*Loader is required for seed loading." >&2; exit 1; }
fi
connect=MOSIPDB
export NLS_LANG=AMERICAN_AMERICA.AL32UTF8

# Keep generated control files, logs and CSV copies outside the repository.
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cp db.sql role_dbuser.sql ddl.sql grants.sql dml.sql "$work/"
cp -R ddl "$work/"
if [[ "${DML_FLAG:-1}" == 1 ]]; then
    cp -R dml "$work/"
fi
cd "$work"

# SQL*Loader's argument parser can reject quoted, lowercase users with Easy Connect.
# Use the same temporary TNS alias and parameter file as the Windows deployment.
printf '%s\n' "$connect=(DESCRIPTION=(ADDRESS=(PROTOCOL=TCP)(HOST=$DB_SERVERIP)(PORT=$DB_PORT))(CONNECT_DATA=(SERVICE_NAME=$DEFAULT_DB_NAME)))" > tnsnames.ora
export TNS_ADMIN="$work"
if [[ "${DML_FLAG:-1}" == 1 ]]; then
    printf '%s\n' "userid='\"master\"@$connect'" > seed_login.par
fi

# SQL*Plus ACCEPT HIDE inside an @script does not reliably read passwords from
# a piped command stream. Keep db.sql and role_dbuser.sql interactive for their
# other callers; for this runner, stream their existing SQL with the already
# validated password substituted, without writing credentials to temporary files.
emit_user_sql() {
    local file="$1" variable="$2" password="$3" line marker="&$2"
    while IFS= read -r line || [[ -n "$line" ]]; do
        if [[ "$line" == "ACCEPT $variable "* || "$line" == "UNDEFINE $variable" ]]; then
            continue
        elif [[ "$line" == *"$marker"* ]]; then
            printf '%s\n' 'SET DEFINE OFF'
            printf '%s%s%s\n' "${line%%"$marker"*}" "$password" "${line#*"$marker"}"
        else
            printf '%s\n' "$line"
        fi
    done < "$file"
}

{
cat <<SQL
SET ECHO OFF
SET VERIFY OFF
SET DEFINE OFF
WHENEVER OSERROR EXIT FAILURE ROLLBACK
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
CONNECT $SU_USER/"$SU_USER_PWD"@$connect
SQL
emit_user_sql db.sql owner_password "$SCHEMA_PWD"
emit_user_sql role_dbuser.sql app_password "$DBUSER_PWD"
cat <<SQL
SET DEFINE OFF
CONNECT "master"/"$SCHEMA_PWD"@$connect
SET FEEDBACK OFF
PROMPT Creating masterdata tables and constraints...
@ddl.sql
PROMPT Applying masterdata grants...
@grants.sql
SQL
if [[ "${DML_FLAG:-1}" == 1 ]]; then
    printf '%s\n' '@dml.sql'
fi
printf '%s\n' 'EXIT SUCCESS'
} | sqlplus -L -S /nolog || {
    if [[ -f seed_controls.sql ]]; then cat seed_controls.sql >&2; fi
    exit 1
}

if [[ "${DML_FLAG:-1}" == 1 ]]; then
    # Validate all CSV headers and count logical source records before loading.
    declare -A expected_rows
    entries=0
    while IFS='|' read -r table columns; do
        columns=${columns%$'\r'}
        [[ "$table" =~ ^[a-z_]+$ && "$columns" =~ ^[A-Za-z_,]+$ ]] || { echo "Invalid seed manifest." >&2; exit 1; }
        [[ -f "seed_$table.ctl" ]] || { echo "Missing control for $table" >&2; exit 1; }
        IFS= read -r header < "dml/master-$table.csv"
        header=${header#$'\xef\xbb\xbf'}
        header=${header%$'\r'}
        [[ "${header,,}" == "${columns,,}" ]] || { echo "Unexpected CSV header: $table" >&2; exit 1; }
        # RFC-style CSV quoting: escaped quotes occur in pairs, and line breaks
        # inside a quoted JSON field belong to the same logical record.
        if ! expected_rows[$table]=$(LC_ALL=C awk '
            NR == 1 { next }
            {
                quoted = (quoted + gsub(/"/, "")) % 2
                if (!quoted) records++
            }
            END {
                if (NR == 0 || quoted) exit 1
                print records + 0
            }
        ' "dml/master-$table.csv"); then
            echo "Malformed CSV or unclosed quoted field: $table" >&2
            exit 1
        fi
        ((entries+=1))
    done < seed_manifest.lst
    files=(dml/master-*.csv)
    [[ "$entries" -gt 0 && "$entries" -eq "${#files[@]}" ]] || { echo "CSV manifest mismatch." >&2; exit 1; }

    printf '%s\n' 'WHENEVER OSERROR EXIT FAILURE ROLLBACK' 'WHENEVER SQLERROR EXIT FAILURE ROLLBACK' 'SET SERVEROUTPUT ON' 'DECLARE n NUMBER;' 'BEGIN' > seed_verify.sql
    total=0
    while IFS='|' read -r table columns; do
        echo "Loading master-$table.csv"
        if ! sqlldr parfile=seed_login.par "control=seed_$table.ctl" "log=seed_$table.log" "bad=seed_$table.bad" <<< "$SCHEMA_PWD"; then
            cat "seed_$table.log" >&2 || true
            echo "Seed load stopped; earlier commits may remain." >&2
            exit 1
        fi
        count=$(awk 'tolower($0) ~ /^[[:space:]]*[0-9]+[[:space:]]+rows?[[:space:]]+successfully loaded\./ {print $1}' "seed_$table.log")
        [[ "$count" =~ ^[0-9]+$ ]] || { echo "Cannot verify SQL*Loader count for $table" >&2; exit 1; }
        [[ "$count" -eq "${expected_rows[$table]}" ]] || { echo "Source row count mismatch: $table (expected ${expected_rows[$table]}, loaded $count)" >&2; exit 1; }
        printf '  SELECT COUNT(*) INTO n FROM "master"."%s";\n' "$table" >> seed_verify.sql
        printf "  IF n <> %s THEN RAISE_APPLICATION_ERROR(-20004,'Unexpected row count: %s'); END IF;\n" "$count" "$table" >> seed_verify.sql
        total=$((total + count))
    done < seed_manifest.lst
    # Write PL/SQL directly: SQL*Plus PROMPT can strip trailing semicolons from spooled SQL.
    cat >> seed_verify.sql <<'SQL'
  SELECT COUNT(*) INTO n FROM "master"."identity_schema"
    WHERE "schema_json" IS NULL OR "schema_json" IS NOT JSON (STRICT);
  IF n <> 0 THEN RAISE_APPLICATION_ERROR(-20009,'Invalid identity schema JSON'); END IF;
  SELECT COUNT(*) INTO n FROM "master"."ui_spec"
    WHERE "json_spec" IS NULL OR "json_spec" IS NOT JSON (STRICT);
  IF n <> 0 THEN RAISE_APPLICATION_ERROR(-20010,'Invalid UI specification JSON'); END IF;
  -- Preserve the source rows even when the export is missing referenced schemas.
  SELECT COUNT(*) INTO n FROM "master"."ui_spec" u
    WHERE NOT EXISTS (
      SELECT 1 FROM "master"."identity_schema" s
      WHERE s."id" = u."identity_schema_id" AND s."id_version" = u."identity_schema_version"
    );
  IF n <> 0 THEN
    DBMS_OUTPUT.PUT_LINE('WARNING: ' || n || ' UI specifications reference identity schemas missing from the seed data.');
  END IF;
END;
/
PROMPT Refreshing masterdata materialized view...
BEGIN
  DBMS_MVIEW.REFRESH('"master"."mv_syncjob_max_times"', 'C');
END;
/
EXIT SUCCESS
SQL
    sqlplus -L -S "\"master\"@$connect" @seed_verify.sql <<< "$SCHEMA_PWD"
    echo "Verified $total CSV seed rows in $entries tables."
fi
