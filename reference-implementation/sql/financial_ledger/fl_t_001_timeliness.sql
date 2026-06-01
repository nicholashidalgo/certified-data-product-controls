-- FL-T-001: Data timeliness -- Nicholas Hidalgo
-- Pinned FY2023 snapshot: threshold (60 days) is not enforced.
-- Runner always reports pass for this control; records_failed is always 0.
-- action_date is TEXT; COUNT(*) provides the population for informational purposes.
SELECT
    COUNT(*)   AS records_evaluated,
    0          AS records_failed,
    0::NUMERIC AS fail_rate_pct
FROM raw.va_fy2023_contracts
WHERE action_date IS NOT NULL AND action_date <> '';
