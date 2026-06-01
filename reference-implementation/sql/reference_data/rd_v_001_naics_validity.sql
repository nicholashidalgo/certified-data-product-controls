-- RD-V-001: NAICS code must be exactly 6 digits — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                             AS total_non_null_rows,
    SUM(CASE WHEN naics_code !~ '^[0-9]{6}$' THEN 1 ELSE 0 END)                       AS invalid_naics_count,
    ROUND(
        SUM(CASE WHEN naics_code !~ '^[0-9]{6}$' THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 4
    )                                                                                   AS invalid_rate_pct
FROM raw.va_fy2023_contracts
WHERE naics_code IS NOT NULL;
