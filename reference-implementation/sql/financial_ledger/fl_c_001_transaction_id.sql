-- FL-C-001: Transaction unique key completeness — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                              AS total_rows,
    SUM(CASE WHEN contract_award_unique_key IS NULL THEN 1 ELSE 0 END)                   AS null_key_count,
    ROUND(
        SUM(CASE WHEN contract_award_unique_key IS NULL THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 4
    )                                                                                     AS null_rate_pct
FROM raw.va_fy2023_contracts;
