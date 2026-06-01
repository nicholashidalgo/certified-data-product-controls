-- PM-V-001: Recipient UEI format conformity (12 alphanumeric chars) — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                          AS total_rows,
    SUM(CASE WHEN recipient_uei IS NOT NULL AND recipient_uei !~ '^[A-Z0-9]{12}$'
             THEN 1 ELSE 0 END)                                                       AS nonconforming_count,
    ROUND(
        SUM(CASE WHEN recipient_uei IS NOT NULL AND recipient_uei !~ '^[A-Z0-9]{12}$'
                 THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(SUM(CASE WHEN recipient_uei IS NOT NULL THEN 1 ELSE 0 END), 0) * 100, 4
    )                                                                                  AS nonconforming_rate_pct
FROM raw.va_fy2023_contracts;
