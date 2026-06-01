-- GEO-CONF-001: US state codes must be 2-letter uppercase abbreviations -- Nicholas Hidalgo
SELECT
    COUNT(*) FILTER (
        WHERE primary_place_of_performance_country_code = 'USA'
          AND primary_place_of_performance_state_code IS NOT NULL
          AND primary_place_of_performance_state_code <> ''
    )                                                                                                     AS records_evaluated,
    SUM(CASE WHEN primary_place_of_performance_country_code = 'USA'
                  AND primary_place_of_performance_state_code IS NOT NULL
                  AND primary_place_of_performance_state_code <> ''
                  AND primary_place_of_performance_state_code !~ '^[A-Z]{2}$'
             THEN 1 ELSE 0 END)                                                                           AS records_failed,
    ROUND(
        SUM(CASE WHEN primary_place_of_performance_country_code = 'USA'
                      AND primary_place_of_performance_state_code IS NOT NULL
                      AND primary_place_of_performance_state_code <> ''
                      AND primary_place_of_performance_state_code !~ '^[A-Z]{2}$'
                 THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*) FILTER (
            WHERE primary_place_of_performance_country_code = 'USA'
              AND primary_place_of_performance_state_code IS NOT NULL
              AND primary_place_of_performance_state_code <> ''
        ), 0) * 100, 6
    )                                                                                                     AS fail_rate_pct
FROM raw.va_fy2023_contracts;
