-- PM-C-001: Recipient UEI completeness — Nicholas Hidalgo
SELECT
    COUNT(*)                                              AS total_rows,
    SUM(CASE WHEN recipient_uei IS NULL THEN 1 ELSE 0 END) AS null_uei_count,
    ROUND(
        SUM(CASE WHEN recipient_uei IS NULL THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 4
    )                                                     AS null_rate_pct
FROM raw.va_fy2023_contracts;
