-- OH-I-001: Sub-agency code must resolve to the VA toptier agency — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                                AS total_rows,
    SUM(
        CASE
            WHEN awarding_sub_agency_code IS NOT NULL
             AND awarding_agency_code IS NULL
            THEN 1 ELSE 0
        END
    )                                                                                       AS orphan_subagency_count,
    ROUND(
        SUM(
            CASE
                WHEN awarding_sub_agency_code IS NOT NULL
                 AND awarding_agency_code IS NULL
                THEN 1 ELSE 0
            END
        )::NUMERIC / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                                       AS orphan_rate_pct
FROM raw.va_fy2023_contracts;
