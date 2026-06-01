-- OH-V-001: Awarding agency code must be "036" (VA) for this pinned slice -- Nicholas Hidalgo
SELECT
    COUNT(*) FILTER (WHERE awarding_agency_code IS NOT NULL AND awarding_agency_code <> '') AS records_evaluated,
    SUM(CASE WHEN awarding_agency_code IS NOT NULL AND awarding_agency_code <> ''
                  AND awarding_agency_code <> '036' THEN 1 ELSE 0 END)                       AS records_failed,
    ROUND(
        SUM(CASE WHEN awarding_agency_code IS NOT NULL AND awarding_agency_code <> ''
                      AND awarding_agency_code <> '036' THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*) FILTER (WHERE awarding_agency_code IS NOT NULL AND awarding_agency_code <> ''), 0) * 100, 6
    )                                                                                         AS fail_rate_pct
FROM raw.va_fy2023_contracts;
