-- OU-V-001: Award type code validity (must be A, B, C, or D for contracts) — Nicholas Hidalgo
SELECT
    COUNT(*)                                                                           AS total_rows,
    SUM(CASE WHEN contract_award_type NOT IN ('A', 'B', 'C', 'D') THEN 1 ELSE 0 END) AS invalid_type_count,
    ROUND(
        SUM(CASE WHEN contract_award_type NOT IN ('A', 'B', 'C', 'D') THEN 1 ELSE 0 END)::NUMERIC
        / NULLIF(COUNT(*), 0) * 100, 4
    )                                                                                  AS invalid_rate_pct
FROM raw.va_fy2023_contracts
WHERE contract_award_type IS NOT NULL;
