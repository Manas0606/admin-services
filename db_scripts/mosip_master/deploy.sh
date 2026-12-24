#!/usr/bin/env bash
# Oracle 26ai fresh installation. Existing schemas are never dropped automatically.
set -euo pipefail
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
    command -v python3 >/dev/null || { echo "Python 3 is required for seed loading." >&2; exit 1; }
    command -v sqlldr >/dev/null || { echo "Oracle SQL*Loader is required for seed loading." >&2; exit 1; }
    python3 load_csv.py --check
fi
connect="//${DB_SERVERIP}:${DB_PORT}/${DEFAULT_DB_NAME}"
export NLS_LANG=.AL32UTF8

{
cat <<SQL
SET ECHO OFF
SET VERIFY OFF
SET DEFINE OFF
WHENEVER OSERROR EXIT FAILURE ROLLBACK
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
CONNECT $SU_USER/"$SU_USER_PWD"@$connect
@db.sql
$SCHEMA_PWD
@role_dbuser.sql
$DBUSER_PWD
SET DEFINE OFF
CONNECT "master"/"$SCHEMA_PWD"@$connect
@ddl.sql
@grants.sql
SQL
printf '%s\n' 'EXIT SUCCESS'
} | sqlplus -L -S /nolog

if [[ "${DML_FLAG:-1}" == 1 ]]; then
    SCHEMA_PWD="$SCHEMA_PWD" python3 load_csv.py --connect "$connect"
fi
