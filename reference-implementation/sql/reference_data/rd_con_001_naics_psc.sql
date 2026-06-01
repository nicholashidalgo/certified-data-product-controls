-- RD-CON-001: NAICS and PSC presence consistency -- Nicholas Hidalgo
SELECT
    COUNT(*)                                                                                    AS records_evaluated,
    SUM(
        CASE
            WHEN (naics_code IS NULL OR naics_code = '') AND (product_or_service_code IS NOT NULL AND product_or_service_code <> '')
              OR (naics_code IS NOT NULL AND naics_code <> '') AND (product_or_service_code IS NULL OR product_or_service_code = '')
            THEN 1 ELSE 0
        END
    )                                                                                           AS records_failed,
    ROUND(
        SUM(
            CASE
                WHEN (naics_code IS NULL OR naics_code = '') AND (product_or_service_code IS NOT NULL AND product_or_service_code <> '')
                  OR (naics_code IS NOT NULL AND naics_code <> '') AND (product_or_service_code IS NULL OR product_or_service_code = '')
                THEN 1 ELSE 0
            END
        )::NUMERIC / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                                           AS fail_rate_pct
FROM raw.va_fy2023_contracts;
