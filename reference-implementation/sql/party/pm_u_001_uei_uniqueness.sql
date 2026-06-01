-- PM-U-001: Recipient UEI uniqueness in party master context -- Nicholas Hidalgo
-- Grain: one row per distinct recipient_uei. A "duplicate" is a UEI with >1 distinct name.
WITH uei_names AS (
    SELECT
        recipient_uei,
        COUNT(DISTINCT LOWER(TRIM(recipient_name))) AS distinct_names
    FROM raw.va_fy2023_contracts
    WHERE recipient_uei IS NOT NULL AND recipient_uei <> ''
    GROUP BY recipient_uei
)
SELECT
    COUNT(*)                                                               AS records_evaluated,
    SUM(CASE WHEN distinct_names > 1 THEN 1 ELSE 0 END)                   AS records_failed,
    ROUND(
        SUM(CASE WHEN distinct_names > 1 THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 6
    )                                                                      AS fail_rate_pct
FROM uei_names;
