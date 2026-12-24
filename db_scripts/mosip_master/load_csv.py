#!/usr/bin/env python3
"""Load the original masterdata CSVs using Oracle SQL*Loader (conventional path)."""

import argparse
import csv
import getpass
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import uuid

ROOT = Path(__file__).resolve().parent
MANIFEST = re.compile(
    r"^-- LOAD master\.([a-z_]+) \(([A-Za-z_,]+)\) FROM '(\./dml/master-[a-z_]+\.csv)'$",
    re.MULTILINE,
)
BOOLEANS = {"is_active", "is_deleted", "is_permitted"}
TIMESTAMPS = {"cr_dtimes", "upd_dtimes", "del_dtimes"}
NUMBERS = {"method_seq", "priority"}


def field_spec(name, width):
    # Quoted lowercase field names match the existing Oracle DDL.
    bind = r':\"' + name + r'\"'
    expression = None
    if name in BOOLEANS:
        expression = f"TO_BOOLEAN({bind})"
    elif name in TIMESTAMPS:
        expression = (f"CASE WHEN {bind} = 'now()' THEN LOCALTIMESTAMP(6) "
                      f"ELSE TO_TIMESTAMP({bind}, 'YYYY-MM-DD HH24:MI:SS.FF') END")
    elif name in NUMBERS:
        expression = f"TO_NUMBER({bind})"
    result = f'"{name}" CHAR({max(1, width)})'
    if expression:
        result += f' "{expression}"'
    return result


def prepare(work):
    """Validate all CSV headers and records before loading; no seed SQL is built."""
    manifest = MANIFEST.findall((ROOT / "dml.sql").read_text(encoding="utf-8"))
    actual_files = {p.name for p in (ROOT / "dml").glob("master-*.csv")}
    if (not manifest or len(manifest) != len(actual_files)
            or {Path(path).name for _, _, path in manifest} != actual_files):
        raise ValueError("CSV manifest does not match the seed files in dml/.")
    counts = {}
    for table, column_list, relative_path in manifest:
        source = ROOT / relative_path
        if source.name != f"master-{table}.csv" or table in counts:
            raise ValueError(f"Invalid or repeated manifest entry for {table}")
        columns = column_list.lower().split(",")
        if len(set(columns)) != len(columns):
            raise ValueError(f"Duplicate columns in manifest for {table}")
        # Copy bytes, including original UTF-8 BOM, without altering any values.
        shutil.copyfile(source, work / source.name)
        widths = [1] * len(columns)
        count = 0
        with (work / source.name).open(encoding="utf-8-sig", newline="") as stream:
            reader = csv.reader(stream, strict=True)
            if [c.lower() for c in next(reader, [])] != columns:
                raise ValueError(f"Unexpected CSV header: {source.name}")
            for row in reader:
                if len(row) != len(columns):
                    raise ValueError(f"Wrong column count: {source.name}, line {reader.line_num}")
                for i, value in enumerate(row):
                    name = columns[i]
                    if name in BOOLEANS and value and value.lower() not in {"true", "false"}:
                        raise ValueError(f"Invalid Boolean: {source.name}, line {reader.line_num}")
                    if name in NUMBERS and value and not re.fullmatch(r"[+-]?\d+", value):
                        raise ValueError(f"Invalid integer: {source.name}, line {reader.line_num}")
                    widths[i] = max(widths[i], len(value.encode("utf-8")))
                count += 1
        counts[table] = count
        fields = [field_spec(name, width) for name, width in zip(columns, widths)]
        # SQL*Loader otherwise nulls an omitted column. Retain the DDL default,
        # as PostgreSQL COPY does, without duplicating a default value.
        if "is_deleted" not in columns:
            fields.append('"is_deleted" EXPRESSION "DEFAULT"')
        control = (
            "LOAD DATA\nCHARACTERSET AL32UTF8\n"
            f"INFILE '{source.name}'\n"
            "INSERT\nPRESERVE BLANKS\n"
            f'INTO TABLE "master"."{table}"\n'
            "FIELDS CSV WITH EMBEDDED\nTRAILING NULLCOLS\n"
            "(\n  " + ",\n  ".join(fields) + "\n)\n"
        )
        (work / f"{table}.ctl").write_text(control, encoding="ascii")
    # All targets must be empty before the first file is loaded. INSERT mode
    # in SQL*Loader also checks that each individual target is empty.
    guard = """WHENEVER OSERROR EXIT FAILURE ROLLBACK
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
SET DEFINE OFF
SET SERVEROUTPUT ON
DECLARE
  n NUMBER;
BEGIN
  IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'master'
     OR SYS_CONTEXT('USERENV','CON_NAME') = 'CDB$ROOT' THEN
    RAISE_APPLICATION_ERROR(-20001,'Connect as lowercase master in target PDB.');
  END IF;
  SELECT COUNT(*) INTO n FROM nls_database_parameters
    WHERE parameter = 'NLS_CHARACTERSET' AND value = 'AL32UTF8';
  IF n <> 1 THEN RAISE_APPLICATION_ERROR(-20002,'AL32UTF8 required.'); END IF;
"""
    check_empty = "".join(
        f'  SELECT COUNT(*) INTO n FROM "master"."{table}" WHERE ROWNUM = 1;\n'
        f"  IF n <> 0 THEN RAISE_APPLICATION_ERROR(-20003,'{table} is not empty.'); END IF;\n"
        for table in counts
    )
    check_counts = "".join(
        f'  SELECT COUNT(*) INTO n FROM "master"."{table}";\n'
        f"  IF n <> {count} THEN RAISE_APPLICATION_ERROR(-20004,'Unexpected row count: {table}'); END IF;\n"
        f"  DBMS_OUTPUT.PUT_LINE('{table}: ' || n);\n"
        for table, count in counts.items()
    )
    (work / "preflight.sql").write_text(guard + check_empty + "END;\n/\nEXIT SUCCESS\n", encoding="ascii")
    (work / "verify.sql").write_text(
        guard + check_counts + "END;\n/\n@dml.sql\nEXIT SUCCESS\n", encoding="ascii"
    )
    shutil.copyfile(ROOT / "dml.sql", work / "dml.sql")
    return counts


def load(work, counts, connect, container):
    password = os.environ.pop("SCHEMA_PWD", None) or getpass.getpass("Enter master schema password: ")
    if not password or "\n" in password or "\r" in password:
        raise ValueError("A non-empty master password without line breaks is required.")
    env = dict(os.environ, NLS_LANG=".AL32UTF8")
    remote = None
    user = f'"master"@{connect}'

    def run(command, **kwargs):
        prefix = []
        if remote:
            prefix = ["docker", "exec", "-i", "-e", "NLS_LANG=.AL32UTF8", "-w", remote, container]
        return subprocess.run(prefix + command, cwd=work, env=env, check=True, **kwargs)

    try:
        if container:
            candidate = "/tmp/mosip-seed-" + uuid.uuid4().hex
            subprocess.run(["docker", "exec", container, "mkdir", candidate], check=True)
            remote = candidate
            subprocess.run(["docker", "cp", str(work) + "/.", f"{container}:{remote}/"], check=True)
        run(["sqlplus", "-L", "-S", user, "@preflight.sql"], input=password+"\n", text=True, encoding="utf-8")
        for table, count in counts.items():
            print(f"Loading {table}: {count} CSV rows", flush=True)
            if count == 0:
                continue
            try:
                run(["sqlldr", "userid="+user, f"control={table}.ctl", f"log={table}.log",
                     f"bad={table}.bad", "skip=1", "errors=0", "direct=false"],
                    input=password+"\n", text=True, encoding="utf-8")
            except subprocess.CalledProcessError:
                if remote:
                    subprocess.run(["docker", "exec", container, "cat", f"{remote}/{table}.log"], check=False)
                elif (work / f"{table}.log").is_file():
                    print((work / f"{table}.log").read_text(encoding="utf-8", errors="replace"), file=sys.stderr)
                raise
        run(["sqlplus", "-L", "-S", user, "@verify.sql"], input=password+"\n", text=True, encoding="utf-8")
        print(f"Verified {sum(counts.values())} CSV seed rows in {len(counts)} tables.")
    finally:
        if remote:
            subprocess.run(["docker", "exec", container, "rm", "-rf", remote], check=False)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--connect", help="Oracle PDB connect string, //host:port/service")
    parser.add_argument("--container", help="Run the Oracle clients inside this Docker container")
    parser.add_argument("--check", action="store_true", help="Validate all CSVs without connecting to Oracle")
    args = parser.parse_args()
    if not args.check and not re.fullmatch(r"//[A-Za-z0-9._-]+:[0-9]{1,5}/[A-Za-z0-9._-]+", args.connect or ""):
        parser.error("Provide --connect //host:port/service")
    try:
        with tempfile.TemporaryDirectory(prefix="mosip-seed-") as directory:
            work = Path(directory)
            counts = prepare(work)
            if args.check:
                for table, count in counts.items():
                    print(f"{table}: {count}")
                print(f"Validated {sum(counts.values())} CSV rows in {len(counts)} tables (offline).")
            else:
                load(work, counts, args.connect, args.container)
    except (OSError, ValueError, csv.Error, subprocess.CalledProcessError) as exc:
        print(f"CSV load stopped: {exc}", file=sys.stderr)
        if not args.check:
            print("Earlier SQL*Loader commits may remain. Inspect the schema; do not rerun against populated seed tables.", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
