-- RD-C-002: PSC (Product or Service Code) completeness -- Nicholas Hidalgo
SELECT
    COUNT(*)                                                                              AS records_evaluated,
    SUM(CASE WHEN product_or_service_code IS NULL OR product_or_service_code = '' THEN 1 ELSE 0 END) AS records_failed,
    ROUND(
        SUM(CASE WHEN product_or_service_code IS NULL OR product_or_service_code = '' THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                                     AS fail_rate_pct
FROM raw.va_fy2023_contracts;
