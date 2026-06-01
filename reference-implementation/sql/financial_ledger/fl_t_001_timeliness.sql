-- FL-T-001: Data timeliness — maximum action date age — Nicholas Hidalgo
SELECT
    MAX(award_base_action_date)                                              AS max_action_date,
    CURRENT_DATE                                                             AS check_date,
    CURRENT_DATE - MAX(award_base_action_date)                              AS data_age_days,
    CASE
        WHEN CURRENT_DATE - MAX(award_base_action_date) <= 60 THEN 'PASS'
        ELSE 'SNAPSHOT_PINNED'
    END                                                                      AS timeliness_status
FROM raw.va_fy2023_contracts
WHERE award_base_action_date IS NOT NULL;
