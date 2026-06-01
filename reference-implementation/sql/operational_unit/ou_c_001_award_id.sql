-- OU-C-001: Award ID (generated_unique_award_id) completeness — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                          AS total_rows,
    SUM(CASE WHEN generated_unique_award_id IS NULL THEN 1 ELSE 0 END)               AS null_id_count,
    ROUND(
        SUM(CASE WHEN generated_unique_award_id IS NULL THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 4
    )                                                                                 AS null_rate_pct
FROM raw.va_fy2023_contracts;
