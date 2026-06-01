-- OU-C-002: PIID completeness -- Nicholas Hidalgo
-- Runs at award grain against governed.v_award_grain.
SELECT
    COUNT(*)                                                                              AS records_evaluated,
    SUM(CASE WHEN award_id_piid IS NULL OR TRIM(award_id_piid) = '' THEN 1 ELSE 0 END)  AS records_failed,
    ROUND(
        SUM(CASE WHEN award_id_piid IS NULL OR TRIM(award_id_piid) = '' THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                                     AS fail_rate_pct
FROM governed.v_award_grain;
