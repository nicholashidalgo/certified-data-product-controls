-- OH-V-001: Awarding agency code must be "036" (VA) for this pinned slice — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                                  AS total_rows,
    SUM(CASE WHEN awarding_agency_code != '036' THEN 1 ELSE 0 END)                           AS non_va_agency_count,
    ROUND(
        SUM(CASE WHEN awarding_agency_code != '036' THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                                         AS invalid_rate_pct
FROM raw.va_fy2023_contracts
WHERE awarding_agency_code IS NOT NULL;
