CREATE DATABASE trigeminal_neuralgia;

use  trigeminal_neuralgia;
show tables;

select * from trigeminal limit 10;



drop table if exists trigeminal;

ALTER TABLE tri
MODIFY patient_id VARCHAR(50) NOT NULL,
ADD PRIMARY KEY (patient_id); 

alter table tri rename to  trigeminal ;


SELECT 
    patient_id,
    age_years,
    bmi_kg_m2,
    disease_duration_months,
    treatment_group,
    physiotherapy_sessions,
    nrs_3m,
    followup_complete,
    CASE 
        WHEN age_years NOT BETWEEN 18 AND 89 THEN 'Range Error: Age outside 18-89'
        WHEN bmi_kg_m2 NOT BETWEEN 16.0 AND 43.0 THEN 'Range Error: BMI outside 16.0-43.0'
        WHEN disease_duration_months NOT BETWEEN 1 AND 180 THEN 'Range Error: Duration outside 1-180m'
        WHEN treatment_group = 0 AND physiotherapy_sessions > 0 THEN 'Protocol Deviation: Control arm received physiotherapy'
        WHEN treatment_group = 1 AND physiotherapy_sessions = 0 THEN 'Protocol Deviation: Combo arm had 0 physiotherapy sessions'
        WHEN followup_complete = 1 AND nrs_3m IS NULL THEN 'Missing Data: Marked complete without 3M pain score'
        ELSE 'Clean'
    END AS audit_finding
FROM trigeminal
WHERE age_years NOT BETWEEN 18 AND 89
   OR bmi_kg_m2 NOT BETWEEN 16.0 AND 43.0
   OR disease_duration_months NOT BETWEEN 1 AND 180
   OR (treatment_group = 0 AND physiotherapy_sessions > 0)
   OR (treatment_group = 1 AND physiotherapy_sessions = 0)
   OR (followup_complete = 1 AND nrs_3m IS NULL);

SELECT *
FROM trigeminal
WHERE disease_duration_months = 999
   OR age_years = 999
   OR baseline_nrs = 99
   OR nrs_3m = 99
   OR medication_adherence_0_10 = 99;
   
   -- Turn off safe update mode for this session if needed
SET SQL_SAFE_UPDATES = 0;

-- Replace the sentinel code 999 with true NULL
UPDATE trigeminal
SET disease_duration_months = NULL
WHERE disease_duration_months = 999;

-- Verify the fix (should return 0 rows now!)
SELECT patient_id, disease_duration_months
FROM trigeminal
WHERE patient_id IN ('NTG0436', 'NTG0446');


SELECT 
    CASE treatment_group
        WHEN 0 THEN 'Oral Pharmacotherapy Only'
        WHEN 1 THEN 'Oral Pharmacotherapy + Physiotherapy'
    END AS study_arm,
    CASE oral_medication
        WHEN 1 THEN 'Carbamazepine'
        WHEN 2 THEN 'Oxcarbazepine'
        WHEN 3 THEN 'Other Anticonvulsant'
    END AS drug_prescribed,
    COUNT(*) AS patient_count,
    ROUND(AVG(baseline_nrs), 2) AS avg_baseline_pain,
    ROUND(AVG(nrs_3m), 2) AS avg_3month_pain,
    ROUND(AVG(baseline_nrs - nrs_3m), 2) AS mean_pain_improvement,
    SUM(adverse_event_3m) AS adverse_events
FROM trigeminal
WHERE followup_complete = 1
GROUP BY study_arm, drug_prescribed
ORDER BY study_arm, patient_count DESC;

select *from trigeminal;

USE ph;

-- Drop child tables first if re-running
DROP TABLE IF EXISTS treatment_outcomes;
DROP TABLE IF EXISTS baseline_whoqol;
DROP TABLE IF EXISTS medical_history;
DROP TABLE IF EXISTS demographics;

-- 1. Create Parent Table: demographics
CREATE TABLE demographics AS
SELECT patient_id, center_id, age_years, sex, bmi_kg_m2, education_level, employment_status
FROM trigeminal;

ALTER TABLE demographics 
ADD PRIMARY KEY (patient_id);

-- 2. Create Child Table: medical_history
CREATE TABLE medical_history AS
SELECT patient_id, disease_duration_months, pain_branch, bilateral_pain, pain_phenotype,
       comorbidity_count, diabetes, hypertension, anxiety_history, depression_history, prior_treatment_failure
FROM trigeminal;

ALTER TABLE medical_history 
ADD PRIMARY KEY (patient_id),
ADD CONSTRAINT fk_med_patient FOREIGN KEY (patient_id) REFERENCES demographics(patient_id);

-- 3. Create Child Table: baseline_whoqol
CREATE TABLE baseline_whoqol AS
SELECT patient_id, baseline_nrs, whoqol_physical_bl, whoqol_psychological_bl, whoqol_social_bl, whoqol_environment_bl
FROM trigeminal;

ALTER TABLE baseline_whoqol 
ADD PRIMARY KEY (patient_id),
ADD CONSTRAINT fk_qol_patient FOREIGN KEY (patient_id) REFERENCES demographics(patient_id);

-- 4. Create Child Table: treatment_outcomes
CREATE TABLE treatment_outcomes AS
SELECT patient_id, treatment_group, oral_medication, medication_adherence_0_10,
       physiotherapy_sessions, adverse_event_3m, nrs_3m, followup_complete
FROM trigeminal;

ALTER TABLE treatment_outcomes 
ADD PRIMARY KEY (patient_id),
ADD CONSTRAINT fk_out_patient FOREIGN KEY (patient_id) REFERENCES demographics(patient_id);


SELECT 
    CASE m.diabetes WHEN 1 THEN 'Diabetic' ELSE 'Non-Diabetic' END AS diabetes_status,
    COUNT(d.patient_id) AS patient_count,
    ROUND(AVG(d.age_years), 1) AS avg_age,
    ROUND(AVG(w.baseline_nrs), 2) AS avg_baseline_pain,
    ROUND(AVG(w.whoqol_physical_bl), 1) AS avg_physical_qol
FROM demographics d
INNER JOIN medical_history m ON d.patient_id = m.patient_id
INNER JOIN baseline_whoqol w ON d.patient_id = w.patient_id
GROUP BY diabetes_status;


SELECT 
    CASE m.prior_treatment_failure WHEN 1 THEN 'Prior Failure' ELSE 'Treatment Naive' END AS history,
    CASE t.treatment_group WHEN 1 THEN 'Combo (+ Physio)' ELSE 'Oral Only' END AS study_arm,
    COUNT(*) AS completed_patients,
    ROUND(AVG(w.baseline_nrs - t.nrs_3m), 2) AS mean_pain_drop
FROM medical_history m
INNER JOIN baseline_whoqol w ON m.patient_id = w.patient_id
INNER JOIN treatment_outcomes t ON m.patient_id = t.patient_id
WHERE t.followup_complete = 1
GROUP BY history, study_arm
ORDER BY history, study_arm;

select *from demographics; 

select * from medical_history;

select * from baseline_whoqol;

select * from treatment_outcomes;



SHOW DATABASES;


USE trigeminal_neurlgia;

-- Verify your tables are inside
SHOW TABLES;


USE trigeminal_neurlgia;

SELECT 
    d.center_id,
    COUNT(d.patient_id) AS total_enrolled,
    SUM(CASE WHEN t.followup_complete = 1 THEN 1 ELSE 0 END) AS completed_3m,
    SUM(CASE WHEN t.followup_complete = 0 THEN 1 ELSE 0 END) AS dropouts,
    ROUND(SUM(CASE WHEN t.followup_complete = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(d.patient_id), 1) AS dropout_rate_pct,
    ROUND(AVG(w.baseline_nrs - t.nrs_3m), 2) AS avg_pain_reduction
FROM demographics d
INNER JOIN treatment_outcomes t ON d.patient_id = t.patient_id
INNER JOIN baseline_whoqol w ON d.patient_id = w.patient_id
GROUP BY d.center_id
ORDER BY dropout_rate_pct DESC;



SELECT 
    CASE m.pain_branch
        WHEN 1 THEN 'V1 (Ophthalmic)'
        WHEN 2 THEN 'V2 (Maxillary)'
        WHEN 3 THEN 'V3 (Mandibular)'
        WHEN 4 THEN 'Multibranch'
    END AS nerve_branch,
    CASE t.oral_medication
        WHEN 1 THEN 'Carbamazepine'
        WHEN 2 THEN 'Oxcarbazepine'
        WHEN 3 THEN 'Other Anticonvulsant'
    END AS medication,
    COUNT(*) AS senior_patients,
    ROUND(AVG(w.whoqol_physical_bl), 1) AS avg_physical_qol,
    ROUND(AVG(w.baseline_nrs - t.nrs_3m), 2) AS avg_pain_drop
FROM demographics d
INNER JOIN medical_history m ON d.patient_id = m.patient_id
INNER JOIN baseline_whoqol w ON d.patient_id = w.patient_id
INNER JOIN treatment_outcomes t ON d.patient_id = t.patient_id
WHERE d.age_years >= 60 
  AND m.comorbidity_count >= 1
  AND t.followup_complete = 1
GROUP BY nerve_branch, medication
HAVING COUNT(*) >= 5
ORDER BY avg_pain_drop DESC;



WITH RankedResponders AS (
    SELECT 
        d.center_id,
        d.patient_id,
        d.age_years,
        w.baseline_nrs,
        t.nrs_3m,
        (w.baseline_nrs - t.nrs_3m) AS pain_drop,
        RANK() OVER (
            PARTITION BY d.center_id 
            ORDER BY (w.baseline_nrs - t.nrs_3m) DESC
        ) AS center_rank
    FROM demographics d
    INNER JOIN baseline_whoqol w ON d.patient_id = w.patient_id
    INNER JOIN treatment_outcomes t ON d.patient_id = t.patient_id
    WHERE t.followup_complete = 1
)
SELECT * 
FROM RankedResponders
WHERE center_rank <= 2;

