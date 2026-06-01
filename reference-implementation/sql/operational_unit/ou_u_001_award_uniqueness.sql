-- OU-U-001: Award ID uniqueness across prime awards — Nicholas Hidalgo
WITH counts AS (
    SELECT
        generated_unique_award_id,
        COUNT(*) AS occurrence_count
    FROM raw.va_fy2023_contracts
    GROUP BY generated_unique_award_id
)
SELECT
    COUNT(*)                                                               AS distinct_award_ids,
    SUM(CASE WHEN occurrence_count > 1 THEN occurrence_count ELSE 0 END)  AS duplicate_rows,
    ROUND(
        SUM(CASE WHEN occurrence_count > 1 THEN occurrence_count ELSE 0 END)::NUMERIC
        / NULLIF((SELECT COUNT(*) FROM raw.va_fy2023_contracts), 0) * 100, 4
    )                                                                      AS duplicate_rate_pct
FROM counts;
