-- PM-C-002: Recipient name completeness — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                           AS total_rows,
    SUM(CASE WHEN recipient_name IS NULL OR TRIM(recipient_name) = '' THEN 1 ELSE 0 END) AS null_or_blank_count,
    ROUND(
        SUM(CASE WHEN recipient_name IS NULL OR TRIM(recipient_name) = '' THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 4
    )                                                                                  AS null_rate_pct
FROM raw.va_fy2023_contracts;
