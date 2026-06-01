-- OH-I-001: Sub-agency code must resolve to a valid parent toptier agency -- Nicholas Hidalgo
SELECT
    COUNT(*)                                                                                AS records_evaluated,
    SUM(
        CASE
            WHEN awarding_sub_agency_code IS NOT NULL AND awarding_sub_agency_code <> ''
             AND (awarding_agency_code IS NULL OR awarding_agency_code = '')
            THEN 1 ELSE 0
        END
    )                                                                                       AS records_failed,
    ROUND(
        SUM(
            CASE
                WHEN awarding_sub_agency_code IS NOT NULL AND awarding_sub_agency_code <> ''
                 AND (awarding_agency_code IS NULL OR awarding_agency_code = '')
                THEN 1 ELSE 0
            END
        )::NUMERIC / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                                       AS fail_rate_pct
FROM raw.va_fy2023_contracts;
