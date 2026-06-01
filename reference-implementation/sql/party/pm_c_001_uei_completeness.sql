-- PM-C-001: Recipient UEI completeness -- Nicholas Hidalgo
SELECT
    COUNT(*)                                                                AS records_evaluated,
    SUM(CASE WHEN recipient_uei IS NULL OR recipient_uei = '' THEN 1 ELSE 0 END) AS records_failed,
    ROUND(
        SUM(CASE WHEN recipient_uei IS NULL OR recipient_uei = '' THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                       AS fail_rate_pct
FROM raw.va_fy2023_contracts;
