-- GEO-C-001: Place of performance country code completeness — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                                         AS total_rows,
    SUM(CASE WHEN primary_place_of_performance_country_code IS NULL THEN 1 ELSE 0 END)              AS null_country_count,
    ROUND(
        SUM(CASE WHEN primary_place_of_performance_country_code IS NULL THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 4
    )                                                                                                AS null_rate_pct
FROM raw.va_fy2023_contracts;
