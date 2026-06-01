-- RD-CON-001: NAICS and PSC presence consistency — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                                    AS total_rows,
    SUM(
        CASE
            WHEN (naics_code IS NULL AND product_or_service_code IS NOT NULL)
              OR (naics_code IS NOT NULL AND product_or_service_code IS NULL)
            THEN 1 ELSE 0
        END
    )                                                                                           AS mixed_presence_count,
    ROUND(
        SUM(
            CASE
                WHEN (naics_code IS NULL AND product_or_service_code IS NOT NULL)
                  OR (naics_code IS NOT NULL AND product_or_service_code IS NULL)
                THEN 1 ELSE 0
            END
        )::NUMERIC / NULLIF(COUNT(*), 0) * 100, 4
    )                                                                                           AS inconsistent_rate_pct
FROM raw.va_fy2023_contracts;
