-- OU-C-002: PIID completeness on contract awards — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                      AS total_rows,
    SUM(CASE WHEN award_id_piid IS NULL OR TRIM(award_id_piid) = '' THEN 1 ELSE 0 END) AS null_piid_count,
    ROUND(
        SUM(CASE WHEN award_id_piid IS NULL OR TRIM(award_id_piid) = '' THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 4
    )                                                                             AS null_rate_pct
FROM raw.va_fy2023_contracts;
