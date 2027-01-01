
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

2. **Primary Efficacy & Safety Summary Table**
    SQL query—showing how 439 completed patients responded to each medication and physiotherapy combination at 3 months.


<img width="641" height="193" alt="image" src="https://github.com/user-attachments/assets/f83d3107-75e5-4ce9-b752-1aa7cfee3910" />

• Study Completion: Out of 487 enrolled patients, 439 (90.1%) completed the 3-month follow-up (256 in the Combination arm and 183 in the Oral Only arm).
• Adding Physiotherapy Boosted Pain Relief: Every medication achieved noticeably greater pain reduction when paired with physiotherapy (+1.76 to +1.94 points) compared to oral medication alone (+1.00 to +1.21 points).
• Highest Efficacy Regimen: Oxcarbazepine + Physiotherapy produced the largest mean pain drop (+1.94 points, lowering pain from 7.21 to 5.26), though it also recorded the highest adverse event rate (37.7%).
• Prescribing & Safety Balance: Carbamazepine was the most frequently prescribed drug (291 completed patients total) and offered a steady balance between pain relief and lower side-effect rates (23.9%–26.4%).

3. **Baseline Comorbidity & Quality of Life Comparison**
    across all 487 enrolled patients, comparing Non-Diabetic (n = 427) versus Diabetic (n = 60) subjects before starting treatment.

<img width="481" height="73" alt="image" src="https://github.com/user-attachments/assets/3b9d9c14-a0ab-4956-9ecb-cdcb0f16bea5" />

• Diabetes Prevalence: Out of 487 enrolled patients, 60 (12.3%) had comorbid diabetes (avg_age = 60.0 years), while 427 (87.7%) were non-diabetic (avg_age = 57.2 years).
• Comparable Baseline Pain & Quality of Life: Diabetic patients did not present with worse trigeminal pain (6.90 vs. 7.18 NRS) or lower baseline physical quality of life (55.3 vs. 52.1 WHOQOL-BREF) compared to non-diabetic patients—confirming well-balanced baseline pain severity across comorbidity subgroups prior to intervention.

4.**Prior Treatment History Subgroup Analysis**
across all 439 completed patients—comparing how Prior Treatment Failure (n = 179) versus Treatment-Naive (n = 260) patients responded to combination therapy (Oral + Physiotherapy) versus Oral Only.


<img width="401" height="121" alt="image" src="https://github.com/user-attachments/assets/8409c461-7b8c-4ed0-b515-06e150f951e1" />


• Strongest Response in Refractory Patients: Patients with a history of prior treatment failure achieved the greatest overall pain reduction when receiving Combination Therapy (Oral + Physiotherapy), recording a +1.91-point mean pain drop (n = 119) compared to +1.33 points on Oral Only (n = 60).
• Consistent Physiotherapy Benefit Across Both Cohorts: Adding physiotherapy improved 3-month pain relief in both subgroups—boosting pain reduction by +0.58 points in prior-failure patients (1.91 vs. 1.33) and by +0.65 points in treatment-naive patients (1.72 vs. 1.07).
• Clinical Takeaway: Multimodal therapy (anticonvulsant + physiotherapy) is especially valuable for patients who previously failed standard oral monotherapy.

5.**Multi-Center Enrollment, Attrition (Dropout), and Efficacy Audit**
across all 4 clinical study sites (center_id 1–4), accounting for all 487 enrolled patients (439 completed + 48 dropouts = 9.9% overall trial attrition rate).

<img width="561" height="121" alt="image" src="https://github.com/user-attachments/assets/6cf9416b-3f9b-4a1e-997c-b3b843d6f22b" />


• Enrollment Volume vs. Retention: Center 1 was the highest-recruiting site (185 patients, 38.0% of total trial enrollment) and achieved the lowest dropout rate at 7.6% (14 dropouts), demonstrating strong patient retention.
• Sites Requiring Clinical Monitoring: Center 4 (12.6% dropout rate) and Center 3 (11.9% dropout rate) had the highest 3-month patient attrition—making them primary targets for Clinical Research Associate (CRA) site-monitoring follow-up.
• Consistent Efficacy Across Sites: Average 3-month pain reduction remained uniform across all four centers (+1.41 to +1.55 NRS points), confirming consistent protocol execution and outcome measurement across sites.

6.**4-Table Senior Comorbid Subgroup Analysis**
(age_years >= 60, comorbidity_count >= 1, followup_complete = 1, filtered to subgroups with n >= 5), revealing how older patients with comorbidities responded across specific trigeminal nerve branches and anticonvulsants.

<img width="481" height="193" alt="image" src="https://github.com/user-attachments/assets/821a7c4a-5c61-49d4-bf9c-deea9dde7d14" />

• Strongest Relief in Senior Patients: Senior comorbid patients with V2 (Maxillary) neuralgia treated with Oxcarbazepine (n = 10) achieved the highest pain reduction (+2.00 NRS points), despite starting with the lowest baseline physical quality of life (48.1 WHOQOL-BREF).
• Most Common Senior Presentation: V3 (Mandibular) neuralgia treated with Carbamazepine was the largest senior comorbid cohort (n = 43, 35.5% of the 121 patients shown), delivering a steady +1.47-point mean pain reduction.
• Anatomical Branch Trends: V2 (Maxillary) subgroups consistently showed stronger pain relief (+1.71 to +2.00) compared to V1 (Ophthalmic) patients on Carbamazepine (+1.29), highlighting anatomical variation in treatment response among older adults.

7.**Top Clinical Responders per Study Center**
(RANK() Window Function Output), highlighting the 13 top-responding patients (center_rank <= 2) across all 4 centers who achieved the greatest 3-month pain relief (5- to 6-point NRS reductions).

<img width="641" height="337" alt="image" src="https://github.com/user-attachments/assets/f0a71b5d-1ab9-41f7-8c33-e81ef5ed03ea" />



• Peak Trial Response (+6 NRS Reduction): Center 2 (NTG0394) and Center 4 (NTG0068, NTG0458) recorded the maximum observed pain reduction in the study (+6 points), while Center 1 (NTG0014, NTG0215, NTG0366) and Center 3 (NTG0150, NTG0152, NTG0236, NTG0392) tied for top site honors at +5 points.
• Complete Pain Remission (nrs_3m = 0): Three top responders—NTG0394 (Center 2, baseline 6 -> 0), NTG0449 (Center 2, baseline 5 -> 0), and NTG0150 / NTG0236 (Center 3, baseline 5 -> 0)—achieved complete symptom resolution (0/10 pain) at Month 3.
• Efficacy Across Extremes of Age: Top clinical response was not restricted to younger adults—patients aged 81 (NTG0215) and 88 (NTG0150) achieved the same +5-point maximum site pain reduction as a 30-year-old (NTG0366).
• CDM Source-Data Verification (SDV) Value: Partitioning rankings by center_id automatically flags extreme super-responders at each hospital site for targeted source-document verification during clinical audits.







## 7. Repository Contents
* `trigeminal_cdm_analysis.sql` — Complete SQL script covering schema normalization, PK/FK constraints, CDM edit checks, data cleaning, views, multi-table joins, and window functions.
* `erd_diagram.png` — Entity-Relationship Diagram reverse-engineered in MySQL Workbench.

---

## 8. Tools & Future Enhancements
* **Tools Used:** MySQL 8.0, MySQL Workbench (SQL Scripting, Data Cleaning, Reverse Engineering ERD), GitHub.
* **Next Milestone:** Connecting the normalized `trigeminal_neurlgia` MySQL database to **Power BI Desktop** to build an interactive 1-page clinical monitoring and efficacy dashboard.













