-- FL-C-001b: Action date completeness -- Nicholas Hidalgo
SELECT
    COUNT(*)                                                                 AS records_evaluated,
    SUM(CASE WHEN action_date IS NULL OR action_date = '' THEN 1 ELSE 0 END) AS records_failed,
    ROUND(
        SUM(CASE WHEN action_date IS NULL OR action_date = '' THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                        AS fail_rate_pct
FROM raw.va_fy2023_contracts;
