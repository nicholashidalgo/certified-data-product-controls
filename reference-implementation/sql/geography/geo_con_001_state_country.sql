-- GEO-CON-001: Domestic awards (country=USA) must have non-null state code — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                                             AS total_rows,
    SUM(
        CASE
            WHEN primary_place_of_performance_country_code = 'USA'
             AND primary_place_of_performance_state_code IS NULL
            THEN 1 ELSE 0
        END
    )                                                                                                    AS domestic_missing_state_count,
    ROUND(
        SUM(
            CASE
                WHEN primary_place_of_performance_country_code = 'USA'
                 AND primary_place_of_performance_state_code IS NULL
                THEN 1 ELSE 0
            END
        )::NUMERIC / NULLIF(COUNT(*), 0) * 100, 4
    )                                                                                                    AS inconsistent_rate_pct
FROM raw.va_fy2023_contracts;
