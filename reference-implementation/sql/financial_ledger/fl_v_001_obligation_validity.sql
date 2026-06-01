-- FL-V-001: Obligation amount range validity (outlier check) -- Nicholas Hidalgo
-- federal_action_obligation is TEXT; cast to NUMERIC for comparison.
SELECT
    COUNT(*) FILTER (WHERE federal_action_obligation IS NOT NULL AND federal_action_obligation <> '') AS records_evaluated,
    SUM(CASE WHEN federal_action_obligation IS NOT NULL AND federal_action_obligation <> ''
                  AND (
                      federal_action_obligation::NUMERIC < -10000000000
                      OR federal_action_obligation::NUMERIC > 10000000000
                  ) THEN 1 ELSE 0 END)                                                               AS records_failed,
    ROUND(
        SUM(CASE WHEN federal_action_obligation IS NOT NULL AND federal_action_obligation <> ''
                      AND (
                          federal_action_obligation::NUMERIC < -10000000000
                          OR federal_action_obligation::NUMERIC > 10000000000
                      ) THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*) FILTER (WHERE federal_action_obligation IS NOT NULL AND federal_action_obligation <> ''), 0) * 100, 6
    )                                                                                                AS fail_rate_pct
FROM raw.va_fy2023_contracts;
