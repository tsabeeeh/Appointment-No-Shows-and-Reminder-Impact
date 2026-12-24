#!/usr/bin/env python3
"""Build the NoShowOps warehouse on DuckDB from the shipped T-SQL."""
import argparse, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit  # noqa: E402
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SQL = os.path.join(ROOT, "sql")


def run_ddl(con, path):
    text = kit.t2d.load(path)
    for stmt in kit.t2d.split_statements(kit.ddl_to_duck(text)):
        con.execute(stmt)
    return text


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--data", default=os.path.join(ROOT, "data", "raw", "KaggleV2-May-2016.csv"))
    ap.add_argument("--db", default=os.path.join(ROOT, "run", "noshow.duckdb"))
    args = ap.parse_args()
    con = kit.connect(args.db)
    raw = run_ddl(con, os.path.join(SQL, "02_staging_ddl.sql"))
    # The source header uses "No-show"; rename it once here so the staging DDL can
    # use a legal identifier, then load through the same cast-to-DDL logic.
    con.execute("CREATE OR REPLACE VIEW raw_src AS SELECT * FROM read_csv('%s', header=true, all_varchar=true)" % args.data)
    con.execute("""CREATE OR REPLACE VIEW raw_named AS SELECT PatientId, AppointmentID, Gender, ScheduledDay,
                   AppointmentDay, Age, Neighbourhood, Scholarship, Hipertension, Diabetes, Alcoholism,
                   Handcap, SMS_received, "No-show" AS No_show FROM raw_src""")
    cols = kit.parse_columns(raw, "stg_appointments_raw")
    names = ", ".join(c for c, _ in cols)
    exprs = ", ".join('CAST(NULLIF(TRIM("%s"), \'\') AS %s)' % (c, t) for c, t in cols)
    con.execute("INSERT INTO dbo.stg_appointments_raw (%s) SELECT %s FROM raw_named" % (names, exprs))
    print("loaded  stg_appointments_raw %8d" % con.execute("SELECT count(*) FROM dbo.stg_appointments_raw").fetchone()[0])
    kit.run_script(con, os.path.join(SQL, "03b_type_staging.sql"))
    run_ddl(con, os.path.join(SQL, "04_warehouse_ddl.sql"))
    kit.run_script(con, os.path.join(SQL, "05_etl_warehouse.sql"))
    for t in ("DimDate", "DimPatient", "DimNeighbourhood", "DimLeadTime", "FactAppointments"):
        print("built   %-18s %8d" % (t, con.execute("SELECT count(*) FROM dbo.%s" % t).fetchone()[0]))
    con.close()


if __name__ == "__main__":
    main()
