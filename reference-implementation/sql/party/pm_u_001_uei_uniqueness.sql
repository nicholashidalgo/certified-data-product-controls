-- PM-U-001: Recipient UEI uniqueness in party master — Nicholas Hidalgo
WITH dedup AS (
    SELECT
        recipient_uei,
        COUNT(*) AS occurrence_count
    FROM raw.va_fy2023_party_master
    GROUP BY recipient_uei
)
SELECT
    COUNT(*)                                                              AS total_uei_values,
    SUM(CASE WHEN occurrence_count > 1 THEN occurrence_count ELSE 0 END) AS duplicate_rows,
    ROUND(
        SUM(CASE WHEN occurrence_count > 1 THEN occurrence_count ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 4
    )                                                                     AS duplicate_rate_pct
FROM dedup;
