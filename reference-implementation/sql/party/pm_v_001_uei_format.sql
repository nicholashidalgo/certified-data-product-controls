-- PM-V-001: Recipient UEI format conformity (12 alphanumeric chars) -- Nicholas Hidalgo
SELECT
    COUNT(*) FILTER (WHERE recipient_uei IS NOT NULL AND recipient_uei <> '') AS records_evaluated,
    SUM(CASE WHEN recipient_uei IS NOT NULL AND recipient_uei <> ''
                  AND recipient_uei !~ '^[A-Z0-9]{12}$' THEN 1 ELSE 0 END)    AS records_failed,
    ROUND(
        SUM(CASE WHEN recipient_uei IS NOT NULL AND recipient_uei <> ''
                      AND recipient_uei !~ '^[A-Z0-9]{12}$' THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*) FILTER (WHERE recipient_uei IS NOT NULL AND recipient_uei <> ''), 0) * 100, 6
    )                                                                           AS fail_rate_pct
FROM raw.va_fy2023_contracts;
