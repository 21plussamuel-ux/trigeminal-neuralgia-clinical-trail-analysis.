# <p align = " center" > trigeminal-neuralgia-clinical-trail-analysis. </p>
End-to-end SQL project analyzing clinical trial trends using MySQL workbench.
Includes ERD diagram and power BI analysis.


**Clinical Trials Dataset → MySQL → Data Cleaning → SQL Analysis → Power BI Dashboard♠**

# <p align = " center" > Project Overview </p>
The healthcare industry produces massive amounts of clinical research data.
Thousands of clinical trials are conducted globally to evaluate new drugs, treatments, and medical interventions.
so one of the most neglected disease trigeminal neuralgia is 
This project focuses on transforming raw clinical trial data into a structured relational database and extracting meaningful insights about ** trigeminal neuralgia** clinicaltrail.

The analysis helps identify:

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
