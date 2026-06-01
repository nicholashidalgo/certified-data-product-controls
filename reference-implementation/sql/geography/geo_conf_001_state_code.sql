-- GEO-CONF-001: US state codes must be 2-letter uppercase abbreviations — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                                              AS total_non_null_rows,
    SUM(CASE WHEN primary_place_of_performance_state_code !~ '^[A-Z]{2}$' THEN 1 ELSE 0 END)            AS nonconforming_count,
    ROUND(
        SUM(CASE WHEN primary_place_of_performance_state_code !~ '^[A-Z]{2}$' THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                                                     AS nonconforming_rate_pct
FROM raw.va_fy2023_contracts
WHERE primary_place_of_performance_country_code = 'USA'
  AND primary_place_of_performance_state_code IS NOT NULL;
