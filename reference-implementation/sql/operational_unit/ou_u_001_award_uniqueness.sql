-- OU-U-001: Award unique key uniqueness -- Nicholas Hidalgo
-- Runs at award grain against governed.v_award_grain (already one row per award key).
-- Checks that the view itself contains no duplicate contract_award_unique_key rows.
WITH key_counts AS (
    SELECT contract_award_unique_key, COUNT(*) AS cnt
    FROM governed.v_award_grain
    GROUP BY contract_award_unique_key
)
SELECT
    COUNT(*)                                                               AS records_evaluated,
    SUM(CASE WHEN cnt > 1 THEN 1 ELSE 0 END)                              AS records_failed,
    ROUND(
        SUM(CASE WHEN cnt > 1 THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                      AS fail_rate_pct
FROM key_counts;
