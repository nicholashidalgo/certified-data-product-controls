-- GEO-V-001: Country code must be valid ISO 3166-1 alpha-3 (3 uppercase letters) -- Nicholas Hidalgo
SELECT
    COUNT(*) FILTER (WHERE primary_place_of_performance_country_code IS NOT NULL AND primary_place_of_performance_country_code <> '') AS records_evaluated,
    SUM(CASE WHEN primary_place_of_performance_country_code IS NOT NULL AND primary_place_of_performance_country_code <> ''
                  AND primary_place_of_performance_country_code !~ '^[A-Z]{3}$' THEN 1 ELSE 0 END)                                    AS records_failed,
    ROUND(
        SUM(CASE WHEN primary_place_of_performance_country_code IS NOT NULL AND primary_place_of_performance_country_code <> ''
                      AND primary_place_of_performance_country_code !~ '^[A-Z]{3}$' THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*) FILTER (WHERE primary_place_of_performance_country_code IS NOT NULL AND primary_place_of_performance_country_code <> ''), 0) * 100, 6
    )                                                                                                                                  AS fail_rate_pct
FROM raw.va_fy2023_contracts;
