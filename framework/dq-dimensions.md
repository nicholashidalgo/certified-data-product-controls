# Data Quality Dimensions
# Nicholas Hidalgo

This file defines the seven data quality dimensions used across all controls in this control plane.
Every control in `control-library.yaml` is tagged with exactly one dimension.

---

## 1. Completeness

A field or record is present and non-null where the business rules require a value.
Completeness failures indicate missing data that should exist — null required fields,
absent records, or truncated populations.

**Measurement:** `(non-null count / expected count) × 100`

---

## 2. Validity

Values conform to the defined format, range, enumeration, or business rule for that field.
A value can be present (complete) but invalid — e.g., a negative obligation amount,
a date outside the allowed range, or a code not in the reference list.

**Measurement:** `(conforming value count / total non-null count) × 100`

---

## 3. Uniqueness

No unintended duplicate records exist for a defined grain. Uniqueness failures cause
double-counting in aggregations, inflated metrics, and incorrect joins.

**Measurement:** `(distinct key count / total record count) × 100`

---

## 4. Consistency

Values are coherent across fields, tables, or systems. A record is internally
consistent when its fields do not contradict each other (e.g., end date >= start date),
and cross-system consistent when the same fact reports the same value in multiple places.

**Measurement:** `(records with no contradictions / total records) × 100`

---

## 5. Timeliness

Data is available and current within the expected latency window. A dataset is timely
if its maximum data age does not exceed the declared refresh expectation in the data contract.

**Measurement:** `(current date − max(last_modified_date)) ≤ SLA threshold`

---

## 6. Integrity

Referential and relational rules hold. Every foreign key references a valid parent;
every required relationship exists. Integrity failures cause orphan records, broken joins,
and aggregation gaps.

**Measurement:** `(records with valid foreign keys / total records) × 100`

---

## 7. Conformity

Values match the defined format, schema, or standard (e.g., ISO 3166 country codes,
UEI format, NAICS code length). Conformity is a structural validity check — it catches
malformed values even when a semantic business rule is not violated.

**Measurement:** `(records matching format pattern / total non-null records) × 100`

---

## Dimension coverage matrix

| Dimension | Contract | Ingest | Profile | Remediation |
|---|---|---|---|---|
| Completeness | required field list | null check | null rate | issue if < threshold |
| Validity | accepted values | range/enum check | invalid rate | issue if > threshold |
| Uniqueness | grain definition | dedup check | duplicate rate | issue if > 0 |
| Consistency | cross-field rules | rule check | inconsistency rate | issue if > threshold |
| Timeliness | refresh expectation | age check | staleness | issue if > SLA |
| Integrity | FK rules | orphan check | orphan rate | issue if > 0 |
| Conformity | format spec | pattern check | nonconforming rate | issue if > threshold |
