-- PM-C-002: Recipient name completeness -- Nicholas Hidalgo
SELECT
    COUNT(*)                                                                               AS records_evaluated,
    SUM(CASE WHEN recipient_name IS NULL OR TRIM(recipient_name) = '' THEN 1 ELSE 0 END)  AS records_failed,
    ROUND(
        SUM(CASE WHEN recipient_name IS NULL OR TRIM(recipient_name) = '' THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                                      AS fail_rate_pct
FROM raw.va_fy2023_contracts;
