# DATA_CONTRACT.md — Source Manifest
# Nicholas Hidalgo

This file is the authoritative source manifest for the USAspending.gov reference implementation.
All row counts, checksums, and provenance recorded here come from a real loader run. No values
are fabricated. Every metric traces to `reference-implementation/data/raw/load_manifest.json`.

---

## Snapshot Pin

| Attribute | Value |
|---|---|
| Source system | USAspending.gov (public domain, U.S. Government Works) |
| Agency | Department of Veterans Affairs |
| Agency toptier code | 036 |
| Fiscal year | FY2023 |
| Award date range | 2022-10-01 through 2023-09-30 (action_date filter) |
| Award types | A (BPA Call), B (Purchase Order), C (Delivery Order), D (Definitive Contract) |

---

## API Endpoint and Request Body

**Endpoint:** `POST https://api.usaspending.gov/api/v2/bulk_download/awards/`

**Request body (exact):**
```json
{
  "filters": {
    "prime_award_types": ["A", "B", "C", "D"],
    "date_type": "action_date",
    "date_range": {
      "start_date": "2022-10-01",
      "end_date": "2023-09-30"
    },
    "agencies": [
      {
        "type": "awarding",
        "tier": "toptier",
        "name": "Department of Veterans Affairs"
      }
    ]
  },
  "file_format": "csv"
}
```

**Status polling:** `GET https://api.usaspending.gov/api/v2/bulk_download/status/?file_name=<file_name>`

---

## Pull Details

| Attribute | Value |
|---|---|
| Pull date | 2026-06-01 |
| Source file name | All_PrimeTransactions_2026-06-01_H13M53S43810216.zip |
| Source file URL | https://files.usaspending.gov/generated_downloads/All_PrimeTransactions_2026-06-01_H13M53S43810216.zip |
| ZIP SHA-256 | `b78944a4419a63e3baa424a461ef1ee9ffa01fac92181b64aa95ee87546ef075` |
| Total rows in source (pre-cap) | **109,866** |
| Record cap applied | Yes — 50,000 rows retained |
| Retained rows | **50,000** |
| Output file | `reference-implementation/data/raw/va_fy2023_contracts.csv` |
| CSV SHA-256 (50k rows) | `edba320e7f4f4df11be28745f27d17da5b6c3bdc4d1b461f375b5c4f210aff2a` |
| CSV size (bytes) | 105,934,674 |

---

## Record Cap — Rationale and Documentation

The full VA FY2023 contracts slice contains **109,866 rows**. A cap of **50,000 rows** was applied
deliberately as a Phase 0 snapshot bound to:

1. Keep the raw data directory at a manageable size for a portfolio demonstration.
2. Ensure the loader completes within a reasonable wall-clock time.
3. Maintain reproducibility — the first 50,000 rows from the sorted bulk download response.

**The capped rows are real data.** No synthetic rows exist. The cap does not affect any controls
or quality patterns, which describe patterns against the loaded table regardless of its size.

The full 109,866-row pull is reproducible by setting `RECORD_CAP = None` in `ingest/loader.py`
and re-running the loader.

---

## No Synthetic Data

No rows in this repository are synthetic. The loader pulls exclusively from USAspending.gov's
public bulk download API. All records are real federal award transactions reported by the
Department of Veterans Affairs for FY2023.

The `reference-implementation/data/` directory is gitignored. Data is reproducible from the
loader. Checksums above allow verification that the loaded file matches the original pull.

---

## PostgreSQL Load Status

PostgreSQL was not loaded during the Phase 0 build run (PGHOST environment variable not set).
To load into PostgreSQL:

1. Set environment variables: `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, `PGPASSWORD`.
2. Re-run `python3 ingest/loader.py`.
3. The loader will create `raw.va_fy2023_contracts` and COPY the CSV into it.
4. Row count will be recorded in `reference-implementation/data/raw/load_manifest.json`.

---

## Field Reference

The bulk download CSV contains the following columns (confirmed from USAspending API, 2025):

| Column | Domain | Notes |
|---|---|---|
| `contract_award_unique_key` | operational_unit | System unique key for the award |
| `award_id_piid` | operational_unit | PIID — the contract number |
| `recipient_uei` | party_master | SAM.gov UEI |
| `recipient_duns` | party_master | Legacy DUNS (deprecated) |
| `recipient_name` | party_master | Recipient organization name |
| `recipient_name_raw` | party_master | Unmodified recipient name |
| `awarding_agency_code` | org_hierarchy | "036" for all VA records |
| `awarding_agency_name` | org_hierarchy | "Department of Veterans Affairs" |
| `awarding_sub_agency_code` | org_hierarchy | Subtier agency code |
| `awarding_sub_agency_name` | org_hierarchy | Subtier agency name |
| `awarding_office_code` | org_hierarchy | Contracting office code |
| `awarding_office_name` | org_hierarchy | Contracting office name |
| `primary_place_of_performance_country_code` | geography | ISO 3166-1 alpha-3 |
| `primary_place_of_performance_state_code` | geography | 2-letter state abbreviation |
| `primary_place_of_performance_city_name` | geography | City |
| `primary_place_of_performance_zip_4` | geography | ZIP+4 |
| `naics_code` | reference_data | 6-digit NAICS |
| `naics_description` | reference_data | NAICS description |
| `product_or_service_code` | reference_data | PSC code |
| `product_or_service_code_description` | reference_data | PSC description |
| `contract_award_type` | operational_unit | A/B/C/D |
| `total_obligated_amount` | financial_ledger | Cumulative obligation |
| `total_outlayed_amount` | financial_ledger | Actual disbursement |
| `award_base_action_date` | financial_ledger | Base action date |
| `period_of_performance_start_date` | financial_ledger | PoP start |
| `period_of_performance_current_end_date` | financial_ledger | PoP end |

---

## DQ Results Status

No DQ controls have been executed in Phase 0. Controls describe patterns only.
Results will be written to `reference-implementation/dq_results/` after Phase 1
(PostgreSQL load + control execution).
