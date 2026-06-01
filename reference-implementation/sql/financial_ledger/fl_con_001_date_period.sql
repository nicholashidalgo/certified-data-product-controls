-- FL-CON-001: Period of performance end date >= start date — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                                  AS total_rows,
    SUM(CASE WHEN period_of_performance_start_date IS NOT NULL
               AND period_of_performance_current_end_date IS NOT NULL
               AND period_of_performance_current_end_date < period_of_performance_start_date
             THEN 1 ELSE 0 END)                                                               AS inverted_period_count,
    ROUND(
        SUM(CASE WHEN period_of_performance_start_date IS NOT NULL
                   AND period_of_performance_current_end_date IS NOT NULL
                   AND period_of_performance_current_end_date < period_of_performance_start_date
                 THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 4
    )                                                                                         AS inconsistent_rate_pct
FROM raw.va_fy2023_contracts;
