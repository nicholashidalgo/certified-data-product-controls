-- GEO-V-001: Country code must be valid ISO 3166-1 alpha-3 (3 uppercase letters) — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                                              AS total_non_null_rows,
    SUM(CASE WHEN primary_place_of_performance_country_code !~ '^[A-Z]{3}$' THEN 1 ELSE 0 END)          AS invalid_country_count,
    ROUND(
        SUM(CASE WHEN primary_place_of_performance_country_code !~ '^[A-Z]{3}$' THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                                                     AS invalid_rate_pct
FROM raw.va_fy2023_contracts
WHERE primary_place_of_performance_country_code IS NOT NULL;
