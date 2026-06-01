# Prompt: Run and Explain DQ Controls

Use this prompt with the `data-quality-analyst` agent to execute all controls and
explain the results.

---

Run all 25 data quality controls defined in framework/control-library.yaml against
the loaded PostgreSQL database.

Steps:
1. Execute tools/control_runner.py to run all controls.
2. Read the output from reference-implementation/dq_results/latest.json.
3. For each control, report: control_id, dimension, grain, records_evaluated,
   records_failed, fail_rate_pct, threshold_value, status.
4. For any control with status != pass, explain the most likely cause and the
   business impact.
5. List any controls that could not run and the missing path.

Do not report any number not present in dq_results. If the result file is missing,
report that the control has not been run.
