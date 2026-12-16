Phase VI Trace Summary (Retail Sales and Profitability Monitoring System)
Student: Blaise Byishimo Ngoga (29359), Group I, PDB: i_29359_blaise_retail_db

This folder must contain TKPROF output for two traced transactions.
- trace_tx_a_tkprof.txt : read-heavy aggregation transaction (branch sales summary)
- trace_tx_b_tkprof.txt : DML transaction under weekend-allowed rule (insert + rollback)

Current status: the trace setup script is present, but neither TKPROF output file has been generated in this repository. Performance comparisons and conclusions remain pending; do not estimate the measurements.

How to generate:
1. Run trace/01_trace_setup_and_runs.sql in SQL*Plus/SQL Developer as a privileged user.
2. Locate generated .trc files in the Diag Trace directory.
3. Format with TKPROF:
   tkprof <traceA.trc> trace\trace_tx_a_tkprof.txt sys=no sort=exeela,fchela
   tkprof <traceB.trc> trace\trace_tx_b_tkprof.txt sys=no sort=exeela,fchela
4. Compare parse/execute/fetch counts and elapsed/cpu times and include conclusions in docs/phase6_report.md.
