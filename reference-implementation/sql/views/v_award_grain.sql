-- Award-grain view collapsed from transaction-grain raw table.
-- Nicholas Hidalgo
--
-- Collapse rule:
--   One row per contract_award_unique_key (= one award).
--   financial_action_obligation is summed across all transactions for the award.
--   total_dollars_obligated is MAX (it is the award-level cumulative total as
--     reported on any transaction for this award; MAX reliably captures the latest value
--     since USAspending carries the running total on each transaction row).
--   action_date is MIN (the base/first action date for the award).
--   All other fields are taken from the most-recent transaction row for the award
--     (ordered by action_date DESC, last_modified_date DESC).
--   This view is the authoritative grain for all OU-* and award-level controls.

CREATE SCHEMA IF NOT EXISTS governed;

DROP VIEW IF EXISTS governed.v_award_grain;

CREATE VIEW governed.v_award_grain AS
WITH ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY contract_award_unique_key
            ORDER BY action_date DESC, last_modified_date DESC
        ) AS rn
    FROM raw.va_fy2023_contracts
),
latest AS (
    SELECT * FROM ranked WHERE rn = 1
),
agg AS (
    SELECT
        contract_award_unique_key,
        SUM(federal_action_obligation::NUMERIC)    AS sum_federal_action_obligation,
        MAX(total_dollars_obligated::NUMERIC)      AS total_dollars_obligated,
        MIN(action_date::DATE)                     AS first_action_date,
        MAX(action_date::DATE)                     AS last_action_date,
        COUNT(*)                                   AS transaction_count
    FROM raw.va_fy2023_contracts
    WHERE federal_action_obligation IS NOT NULL AND federal_action_obligation <> ''
    GROUP BY contract_award_unique_key
)
SELECT
    l.contract_award_unique_key,
    l.award_id_piid,
    l.award_type_code,
    l.award_type,
    l.recipient_uei,
    l.recipient_name,
    l.recipient_name_raw,
    l.awarding_agency_code,
    l.awarding_agency_name,
    l.awarding_sub_agency_code,
    l.awarding_sub_agency_name,
    l.primary_place_of_performance_country_code,
    l.primary_place_of_performance_country_name,
    l.primary_place_of_performance_state_code,
    l.primary_place_of_performance_city_name,
    l.primary_place_of_performance_zip_4,
    l.naics_code,
    l.naics_description,
    l.product_or_service_code,
    l.product_or_service_code_description,
    l.period_of_performance_start_date,
    l.period_of_performance_current_end_date,
    a.sum_federal_action_obligation,
    a.total_dollars_obligated,
    a.first_action_date,
    a.last_action_date,
    a.transaction_count
FROM latest l
JOIN agg a USING (contract_award_unique_key);
