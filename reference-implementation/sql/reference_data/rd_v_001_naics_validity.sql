-- RD-V-001: NAICS code must be exactly 6 digits -- Nicholas Hidalgo
SELECT
    COUNT(*) FILTER (WHERE naics_code IS NOT NULL AND naics_code <> '') AS records_evaluated,
    SUM(CASE WHEN naics_code IS NOT NULL AND naics_code <> ''
                  AND naics_code !~ '^[0-9]{6}$' THEN 1 ELSE 0 END)    AS records_failed,
    ROUND(
        SUM(CASE WHEN naics_code IS NOT NULL AND naics_code <> ''
                      AND naics_code !~ '^[0-9]{6}$' THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*) FILTER (WHERE naics_code IS NOT NULL AND naics_code <> ''), 0) * 100, 6
    )                                                                    AS fail_rate_pct
FROM raw.va_fy2023_contracts;
