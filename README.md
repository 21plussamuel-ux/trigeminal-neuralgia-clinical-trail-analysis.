
# <p align = " center" > Trigeminal Neuralgia Clinical Trial — Clinical Data Management (CDM) & SQL Analysis. </p>
End-to-end SQL project analyzing clinical trial trends using MySQL workbench.
Includes ERD diagram and power BI analysis.


**Clinical Trials Dataset → MySQL → Data Cleaning → SQL Analysis → Power BI Dashboard♠**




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
## 3. Project Architecture
```mermaid
flowchart TD
    A[Clinical Trials Dataset from kaggle] --> B[MySQL Staging Table]
    B --> C[Cleaning raw dataset]
    C --> D[SQL Analysis]
    D --> E[Power BI Dashboard]
```


## 4. Relational Database Architecture (Schema Normalization)
To eliminate flat-file redundancy and enforce referential integrity, the raw 29-column staging table (`trigeminal`) was normalized into **4 relational domain tables** linked via `patient_id` Primary and Foreign Keys (`PK`/`FK`), alongside a human-readable reporting `VIEW` (`trigeminal_decoded`):

| Table Name | Role | Key Variables Included |
| :--- | :--- | :--- |
| **`demographics`** | Parent Table (`PK: patient_id`) | `center_id`, `age_years`, `sex`, `bmi_kg_m2`, `education_level`, `employment_status` |
| **`medical_history`** | Child Table (`FK: patient_id`) | `disease_duration_months`, `pain_branch`, `bilateral_pain`, `pain_phenotype`, `comorbidity_count`, `diabetes`, `hypertension`, `anxiety_history`, `depression_history`, `prior_treatment_failure` |
| **`baseline_whoqol`** | Child Table (`FK: patient_id`) | `baseline_nrs`, `whoqol_physical_bl`, `whoqol_psychological_bl`, `whoqol_social_bl`, `whoqol_environment_bl` |
| **`treatment_outcomes`** | Child Table (`FK: patient_id`) | `treatment_group`, `oral_medication`, `medication_adherence_0_10`, `physiotherapy_sessions`, `adverse_event_3m`, `nrs_3m`, `followup_complete` |

### Entity-Relationship Diagram (ERD)
![Database ERD Diagram]<img width="1920" height="1020" alt="Screenshot 2026-12-31 231045" src="https://github.com/user-attachments/assets/29848c36-98a0-4330-ab33-be8d3d866627" />


---

## 5. Clinical Data Management (CDM) Edit Checks & Data Cleaning
Before performing efficacy aggregations, automated SQL edit checks (`CASE WHEN` + CTE validation rules) were run against the study's official data dictionary to audit range limits, missing follow-up scores, and arm-specific protocol compliance:

* **Range & Biological Plausibility Checks:** Verified `age_years` (18–89), `bmi_kg_m2` (16.0–43.0), `disease_duration_months` (1–180), `NRS` pain scores (0–10), and `WHOQOL-BREF` domains (0–100).
* **Protocol Deviation Check:** Verified that Control Arm subjects (`treatment_group = 0`) recorded `0` physiotherapy sessions and Combination Arm subjects (`treatment_group = 1`) recorded `>= 1` session.
* **Key Data Cleaning Finding & Remediation:**
  * Identified **2 subjects (`NTG0436` and `NTG0446`)** containing the sentinel placeholder value **`999`** in `disease_duration_months` (representing unknown duration rather than 83 years).
  * In alignment with **ALCOA+ clinical data integrity principles**, both patient records were retained for efficacy analysis and `999` was recoded to **`NULL`** via a targeted `UPDATE` statement so baseline duration averages remained unbiased.



---

## 6. Key SQL Analytical Workflows (`trigeminal_cdm_analysis.sql`)
1. **Decoded Reporting Layer (`CREATE VIEW`):** Preserved raw numeric codes in base tables while creating `trigeminal_decoded` to translate integers into clinical labels (`Carbamazepine`, `Oxcarbazepine`, `V1–V3`).
2. **Efficacy & Safety Benefit-Risk Summary:** Grouped completed patients (`followup_complete = 1`) by study arm and anticonvulsant regimen to evaluate `mean_pain_improvement` alongside adverse event rates (`ae_rate_pct`).
3. **Multi-Center Dropout & Quality-of-Life Analysis (`INNER JOIN` + `HAVING`):** Joined across all 4 tables to compare 3-month attrition rates across study centers (`center_id` 1–4) and evaluate outcomes in older comorbid subgroups (`age_years >= 60`).
4. **Top Responder Identification (`RANK()` Window Function):** Used `RANK() OVER (PARTITION BY center_id ORDER BY pain_drop DESC)` inside a CTE to rank top clinical responders within each study center for targeted source-data verification.

---
## 7.Key Findings
1. **Audit Findings**
 The image below shows CDM Range & Protocol Audit Output, showing the exact 2 out-of-range records (NTG0436 and NTG0446) flagged by your SQL edit check—both containing the sentinel placeholder value 999 in (disease_duration_months) (outside the valid 1–180 month protocol limit).

<img width="1041" height="73" alt="image" src="https://github.com/user-attachments/assets/e3bdf5f9-2a64-46a9-9e59-32be499112a5" />

2. ** Primary Efficacy & Safety Summary Table**
    SQL query—showing how 439 completed patients responded to each medication and physiotherapy combination at 3 months.


<img width="641" height="193" alt="image" src="https://github.com/user-attachments/assets/f83d3107-75e5-4ce9-b752-1aa7cfee3910" />

• Study Completion: Out of 487 enrolled patients, 439 (90.1%) completed the 3-month follow-up (256 in the Combination arm and 183 in the Oral Only arm).
• Adding Physiotherapy Boosted Pain Relief: Every medication achieved noticeably greater pain reduction when paired with physiotherapy (+1.76 to +1.94 points) compared to oral medication alone (+1.00 to +1.21 points).
• Highest Efficacy Regimen: Oxcarbazepine + Physiotherapy produced the largest mean pain drop (+1.94 points, lowering pain from 7.21 to 5.26), though it also recorded the highest adverse event rate (37.7%).
• Prescribing & Safety Balance: Carbamazepine was the most frequently prescribed drug (291 completed patients total) and offered a steady balance between pain relief and lower side-effect rates (23.9%–26.4%).


## 7. Repository Contents
* `trigeminal_cdm_analysis.sql` — Complete SQL script covering schema normalization, PK/FK constraints, CDM edit checks, data cleaning, views, multi-table joins, and window functions.
* `erd_diagram.png` — Entity-Relationship Diagram reverse-engineered in MySQL Workbench.

---

## 8. Tools & Future Enhancements
* **Tools Used:** MySQL 8.0, MySQL Workbench (SQL Scripting, Data Cleaning, Reverse Engineering ERD), GitHub.
* **Next Milestone:** Connecting the normalized `trigeminal_neurlgia` MySQL database to **Power BI Desktop** to build an interactive 1-page clinical monitoring and efficacy dashboard.













