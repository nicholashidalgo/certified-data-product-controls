-- OH-C-001: Awarding agency code and name completeness -- Nicholas Hidalgo
SELECT
    COUNT(*)                                                                               AS records_evaluated,
    SUM(CASE WHEN awarding_agency_code IS NULL OR awarding_agency_code = ''
                  OR awarding_agency_name IS NULL OR awarding_agency_name = ''
             THEN 1 ELSE 0 END)                                                            AS records_failed,
    ROUND(
        SUM(CASE WHEN awarding_agency_code IS NULL OR awarding_agency_code = ''
                      OR awarding_agency_name IS NULL OR awarding_agency_name = ''
                 THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                                      AS fail_rate_pct
FROM raw.va_fy2023_contracts;
