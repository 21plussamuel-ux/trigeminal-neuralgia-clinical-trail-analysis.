# <p align = " center" > Trigeminal-neuralgia-clinical-trail-analysis. </p>
End-to-end SQL project analyzing clinical trial trends using MySQL workbench.
Includes ERD diagram and power BI analysis.
<img width="736" height="1308" alt="download (22)" src="https://github.com/user-attachments/assets/79b635f3-fe04-4ecb-9427-f29c4b21962f" />


**Clinical Trials Dataset → MySQL → Data Cleaning → SQL Analysis → Power BI Dashboard♠**

# <p align = " center" > Project Overview </p>
The healthcare industry produces massive amounts of clinical research data.
Thousands of clinical trials are conducted globally to evaluate new drugs, treatments, and medical interventions.
so one of the most neglected disease trigeminal neuralgia is 
This project focuses on transforming raw clinical trial data into a structured relational database and extracting meaningful insights about ** trigeminal neuralgia** clinicaltrail.

The analysis helps identify:

# Trigeminal Neuralgia Clinical Trial — Clinical Data Management (CDM) & SQL Analysis

## 1. Executive Summary & Objective
This project demonstrates an end-to-end **Clinical Data Management (CDM)** and **biostatistical SQL workflow** applied to a **487-patient Trigeminal Neuralgia clinical trial dataset** (29 clinical, demographic, and patient-reported outcome variables). 

Built using **MySQL** and **MySQL Workbench**, the project simulates real-world clinical trial data operations: raw data ingestion, protocol edit checks, sentinel-value remediation, relational schema normalization (following CDISC-style domain separation), and multi-table efficacy/safety reporting.

---

## 2. Clinical Study Context
* **Indication:** Trigeminal Neuralgia (affecting cranial nerve V branches: V1 Ophthalmic, V2 Maxillary, V3 Mandibular, or Multibranch).
* **Study Design:** Two-arm comparative interventional trial across 4 clinical centers (`center_id` 1–4):
  * **Control Arm (`0`):** Oral Pharmacotherapy Only (Carbamazepine, Oxcarbazepine, or Other Anticonvulsants).
  * **Combination Arm (`1`):** Oral Pharmacotherapy + Physiotherapy (1–16 sessions).
* **Primary Endpoints:** 
  * **Efficacy:** 3-month pain score reduction (`baseline_nrs - nrs_3m` on a 0–10 Numerical Rating Scale) and baseline WHOQOL-BREF domain scores.
  * **Safety & Tolerability:** Incidence of treatment-emergent adverse events at 3 months (`adverse_event_3m`) and medication adherence (`0–10` scale).

---

## 3. Relational Database Architecture (Schema Normalization)
To eliminate flat-file redundancy and enforce referential integrity, the raw 29-column staging table (`trigeminal`) was normalized into **4 relational domain tables** linked via `patient_id` Primary and Foreign Keys (`PK`/`FK`), alongside a human-readable reporting `VIEW` (`trigeminal_decoded`):

| Table Name | Role | Key Variables Included |
| :--- | :--- | :--- |
| **`demographics`** | Parent Table (`PK: patient_id`) | `center_id`, `age_years`, `sex`, `bmi_kg_m2`, `education_level`, `employment_status` |
| **`medical_history`** | Child Table (`FK: patient_id`) | `disease_duration_months`, `pain_branch`, `bilateral_pain`, `pain_phenotype`, `comorbidity_count`, `diabetes`, `hypertension`, `anxiety_history`, `depression_history`, `prior_treatment_failure` |
| **`baseline_whoqol`** | Child Table (`FK: patient_id`) | `baseline_nrs`, `whoqol_physical_bl`, `whoqol_psychological_bl`, `whoqol_social_bl`, `whoqol_environment_bl` |
| **`treatment_outcomes`** | Child Table (`FK: patient_id`) | `treatment_group`, `oral_medication`, `medication_adherence_0_10`, `physiotherapy_sessions`, `adverse_event_3m`, `nrs_3m`, `followup_complete` |

### Entity-Relationship Diagram (ERD)
![Database ERD Diagram](<img width="768" height="936" alt="ERD diagram" src="https://github.com/user-attachments/assets/5f35f2ef-5500-41bd-b63e-f6357d4c6b27" />
)

---

## 4. Clinical Data Management (CDM) Edit Checks & Data Cleaning
Before performing efficacy aggregations, automated SQL edit checks (`CASE WHEN` + CTE validation rules) were run against the study's official data dictionary to audit range limits, missing follow-up scores, and arm-specific protocol compliance:

* **Range & Biological Plausibility Checks:** Verified `age_years` (18–89), `bmi_kg_m2` (16.0–43.0), `disease_duration_months` (1–180), `NRS` pain scores (0–10), and `WHOQOL-BREF` domains (0–100).
* **Protocol Deviation Check:** Verified that Control Arm subjects (`treatment_group = 0`) recorded `0` physiotherapy sessions and Combination Arm subjects (`treatment_group = 1`) recorded `>= 1` session.
* **Key Data Cleaning Finding & Remediation:**
  * Identified **2 subjects (`NTG0436` and `NTG0446`)** containing the sentinel placeholder value **`999`** in `disease_duration_months` (representing unknown duration rather than 83 years).
  * In alignment with **ALCOA+ clinical data integrity principles**, both patient records were retained for efficacy analysis and `999` was recoded to **`NULL`** via a targeted `UPDATE` statement so baseline duration averages remained unbiased.

---

## 5. Key SQL Analytical Workflows (`trigeminal_cdm_analysis.sql`)
1. **Decoded Reporting Layer (`CREATE VIEW`):** Preserved raw numeric codes in base tables while creating `trigeminal_decoded` to translate integers into clinical labels (`Carbamazepine`, `Oxcarbazepine`, `V1–V3`).
2. **Efficacy & Safety Benefit-Risk Summary:** Grouped completed patients (`followup_complete = 1`) by study arm and anticonvulsant regimen to evaluate `mean_pain_improvement` alongside adverse event rates (`ae_rate_pct`).
3. **Multi-Center Dropout & Quality-of-Life Analysis (`INNER JOIN` + `HAVING`):** Joined across all 4 tables to compare 3-month attrition rates across study centers (`center_id` 1–4) and evaluate outcomes in older comorbid subgroups (`age_years >= 60`).
4. **Top Responder Identification (`RANK()` Window Function):** Used `RANK() OVER (PARTITION BY center_id ORDER BY pain_drop DESC)` inside a CTE to rank top clinical responders within each study center for targeted source-data verification.

---

## 6. Repository Contents
* `trigeminal_cdm_analysis.sql` — Complete SQL script covering schema normalization, PK/FK constraints, CDM edit checks, data cleaning, views, multi-table joins, and window functions.
* `erd_diagram.png` — Entity-Relationship Diagram reverse-engineered in MySQL Workbench.

---

## 7. Tools & Future Enhancements
* **Tools Used:** MySQL 8.0, MySQL Workbench (SQL Scripting, Data Cleaning, Reverse Engineering ERD), GitHub.
* **Next Milestone:** Connecting the normalized `trigeminal_neurlgia` MySQL database to **Power BI Desktop** to build an interactive 1-page clinical monitoring and efficacy dashboard.





## organizations conducting the most clinical trials
diseases receiving the most research attention
distribution of clinical trials across phases
most commonly tested medical interventions
trends in global clinical research
Project Architecture
Clinical Trials Dataset
↓
PostgreSQL Staging Table
↓
ETL Transformation Pipeline
↓
Normalized Relational Database
↓
SQL Analysis
↓
Power BI Dashboard

Database Schema
organizations
trials
conditions
interventions
trial_conditions
trial_interventions
The dataset was normalized into the following relational tables:

This structure eliminates data duplication and enables efficient relational analysis.

SQL Implementation
The database schema and ETL pipeline are implemented in:

clinical_trials_db.sql
This file includes:

table creation
staging table
ETL transformation
analytical SQL queries
Data Governance & Quality
See /governance for:

Role-based access control (data_steward / data_analyst / reporting_tool) with schema separation (raw / core / reporting)
A full data dictionary with sensitivity notes
Documented requirements-discovery process
Extended data-quality validation queries (reconciliation, orphan checks, duplicate checks, completeness checks)
Governance files:

governance/governance.sql — roles, raw / core / reporting schemas, least-privilege grants, core.load_audit_log, sensitivity comments
governance/data_dictionary.md — column-level dictionary for the governed core schema
governance/requirements_discovery.md — source evaluation, requirements, and success criteria
governance/data_quality_checks.sql — post-load checks (reconciliation, null-date rate, orphans, duplicates, completeness, parse checks)
governance/safe_date_fix.sql — safe_to_date() fix for out-of-range dates (2021-13-40) that crash TO_DATE; apply before relying on null-date handling
Note: governance.sql assumes tables have been moved into raw / core / reporting (see the commented ALTER TABLE ... SET SCHEMA lines). Run the schema-creation + grant parts first, skip CREATE ROLE if you do not want to create real Postgres users, and run data_quality_checks.sql after each load — row_loss and orphan/duplicate checks should return 0, pct_null_dates should be stable.

Dataset
Source: ClinicalTrials.gov

The full dataset contains approximately 496,000 clinical trial records.

Due to GitHub file size limitations, the raw dataset is not included in this repository.

A smaller subset of 1000 rows was used for development and demonstration purposes.

Power BI Dashboard
The project includes a multi-page interactive dashboard.

Page 1 — Clinical Research Overview
Displays high-level insights including:

total clinical trials
research organizations
disease analysis
clinical trial phases
study types
