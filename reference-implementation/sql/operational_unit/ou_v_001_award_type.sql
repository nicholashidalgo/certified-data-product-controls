-- OU-V-001: Award type code validity (must be A, B, C, or D) -- Nicholas Hidalgo
-- Runs at award grain against governed.v_award_grain. Column: award_type_code.
SELECT
    COUNT(*) FILTER (WHERE award_type_code IS NOT NULL AND award_type_code <> '') AS records_evaluated,
    SUM(CASE WHEN award_type_code IS NOT NULL AND award_type_code <> ''
                  AND award_type_code NOT IN ('A','B','C','D') THEN 1 ELSE 0 END) AS records_failed,
    ROUND(
        SUM(CASE WHEN award_type_code IS NOT NULL AND award_type_code <> ''
                      AND award_type_code NOT IN ('A','B','C','D') THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*) FILTER (WHERE award_type_code IS NOT NULL AND award_type_code <> ''), 0) * 100, 6
    )                                                                             AS fail_rate_pct
FROM governed.v_award_grain;
