-- FL-V-001: Obligation amount range validity (outlier check) — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                                   AS total_rows,
    SUM(CASE WHEN total_obligated_amount < -10000000000
              OR total_obligated_amount >  10000000000  THEN 1 ELSE 0 END)                    AS outlier_count,
    ROUND(
        SUM(CASE WHEN total_obligated_amount < -10000000000
                  OR total_obligated_amount >  10000000000 THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                                          AS outlier_rate_pct,
    MIN(total_obligated_amount)                                                                AS min_obligation,
    MAX(total_obligated_amount)                                                                AS max_obligation,
    AVG(total_obligated_amount)                                                                AS avg_obligation
FROM raw.va_fy2023_contracts
WHERE total_obligated_amount IS NOT NULL;
