-- OH-C-001: Awarding agency code and name completeness — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                                AS total_rows,
    SUM(CASE WHEN awarding_agency_code IS NULL THEN 1 ELSE 0 END)                          AS null_agency_code_count,
    SUM(CASE WHEN awarding_agency_name IS NULL THEN 1 ELSE 0 END)                          AS null_agency_name_count,
    ROUND(
        GREATEST(
            SUM(CASE WHEN awarding_agency_code IS NULL THEN 1 ELSE 0 END),
            SUM(CASE WHEN awarding_agency_name IS NULL THEN 1 ELSE 0 END)
        )::NUMERIC / NULLIF(COUNT(*), 0) * 100, 4
    )                                                                                       AS max_null_rate_pct
FROM raw.va_fy2023_contracts;
