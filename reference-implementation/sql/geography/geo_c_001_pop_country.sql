-- GEO-C-001: Place of performance country code completeness -- Nicholas Hidalgo
SELECT
    COUNT(*)                                                                                              AS records_evaluated,
    SUM(CASE WHEN primary_place_of_performance_country_code IS NULL OR primary_place_of_performance_country_code = '' THEN 1 ELSE 0 END) AS records_failed,
    ROUND(
        SUM(CASE WHEN primary_place_of_performance_country_code IS NULL OR primary_place_of_performance_country_code = '' THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                                                     AS fail_rate_pct
FROM raw.va_fy2023_contracts;
