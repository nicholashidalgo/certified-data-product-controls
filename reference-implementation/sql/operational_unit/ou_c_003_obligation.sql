-- OU-C-003: Total obligated amount completeness -- Nicholas Hidalgo
-- Runs at award grain against governed.v_award_grain. Column: total_dollars_obligated.
SELECT
    COUNT(*)                                                                      AS records_evaluated,
    SUM(CASE WHEN total_dollars_obligated IS NULL THEN 1 ELSE 0 END)              AS records_failed,
    ROUND(
        SUM(CASE WHEN total_dollars_obligated IS NULL THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                             AS fail_rate_pct
FROM governed.v_award_grain;
