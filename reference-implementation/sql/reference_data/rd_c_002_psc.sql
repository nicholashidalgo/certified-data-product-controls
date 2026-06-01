-- RD-C-002: PSC (Product or Service Code) completeness — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                        AS total_rows,
    SUM(CASE WHEN product_or_service_code IS NULL THEN 1 ELSE 0 END)               AS null_psc_count,
    ROUND(
        SUM(CASE WHEN product_or_service_code IS NULL THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 4
    )                                                                               AS null_rate_pct
FROM raw.va_fy2023_contracts;
