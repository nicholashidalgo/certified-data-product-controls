-- FL-CON-001: Period of performance end date >= start date -- Nicholas Hidalgo
-- All columns are TEXT; cast to DATE for comparison.
SELECT
    COUNT(*) FILTER (
        WHERE period_of_performance_start_date IS NOT NULL AND period_of_performance_start_date <> ''
          AND period_of_performance_current_end_date IS NOT NULL AND period_of_performance_current_end_date <> ''
    )                                                                                                          AS records_evaluated,
    SUM(CASE WHEN period_of_performance_start_date IS NOT NULL AND period_of_performance_start_date <> ''
                  AND period_of_performance_current_end_date IS NOT NULL AND period_of_performance_current_end_date <> ''
                  AND period_of_performance_current_end_date::DATE < period_of_performance_start_date::DATE
             THEN 1 ELSE 0 END)                                                                                AS records_failed,
    ROUND(
        SUM(CASE WHEN period_of_performance_start_date IS NOT NULL AND period_of_performance_start_date <> ''
                      AND period_of_performance_current_end_date IS NOT NULL AND period_of_performance_current_end_date <> ''
                      AND period_of_performance_current_end_date::DATE < period_of_performance_start_date::DATE
                 THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*) FILTER (
            WHERE period_of_performance_start_date IS NOT NULL AND period_of_performance_start_date <> ''
              AND period_of_performance_current_end_date IS NOT NULL AND period_of_performance_current_end_date <> ''
        ), 0) * 100, 6
    )                                                                                                          AS fail_rate_pct
FROM raw.va_fy2023_contracts;
