-- FL-C-001: Transaction unique key completeness -- Nicholas Hidalgo
SELECT
    COUNT(*)                                                                                                           AS records_evaluated,
    SUM(CASE WHEN contract_transaction_unique_key IS NULL OR contract_transaction_unique_key = '' THEN 1 ELSE 0 END)   AS records_failed,
    ROUND(
        SUM(CASE WHEN contract_transaction_unique_key IS NULL OR contract_transaction_unique_key = '' THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                                                                  AS fail_rate_pct
FROM raw.va_fy2023_contracts;
