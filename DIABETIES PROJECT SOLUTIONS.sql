CREATE TABLE diabetes_healthcare (
    patient_id VARCHAR(20),

    visit_date TIMESTAMP,

    age INT,
    height_cm NUMERIC(5,2),
    weight_kg NUMERIC(5,2),

    hba1c NUMERIC(4,2),
    fasting_blood_glucose NUMERIC(6,2),
    random_blood_glucose NUMERIC(6,2),

    bp_systolic INT,
    bp_diastolic INT,

    treatment_cost_usd NUMERIC(10,2),
    medication_adherence_rate NUMERIC(5,2),

    bmi NUMERIC(5,2),
    bmi_category VARCHAR(20),

    has_hypertension VARCHAR(5),
    glycemic_control_status VARCHAR(20),

    country VARCHAR(50),
    region VARCHAR(50),
    income_group VARCHAR(20),

    month INT,
    year INT,
    year_month VARCHAR(7),

    PRIMARY KEY (patient_id, visit_date)
);




/* =========================================================
BASIC LEVEL — Patient Overview & Screening
========================================================= */

/* Q1 — Show all patient records */
SELECT * FROM diabetes_healthcare;


/* Q2 — Count total number of patients */
SELECT COUNT(*) AS total_patients
FROM diabetes_healthcare;


/* Q3 — List all unique countries represented */
SELECT DISTINCT country
FROM diabetes_healthcare;


/* Q4 — Find average age of patients */
SELECT AVG(age) AS avg_age
FROM diabetes_healthcare;


/* Q5 — Patients with HbA1c ≥ 7 */
SELECT *
FROM diabetes_healthcare
WHERE hba1c >= 7;


/* Q6 — Patients classified as Obese */
SELECT *
FROM diabetes_healthcare
WHERE bmi_category = 'Obese';


/* Q7 — Count patients with hypertension */
SELECT COUNT(*) AS hypertension_patients
FROM diabetes_healthcare
WHERE has_hypertension = 'Yes';


/* Q8 — Avg BMI by gender */
-- Gender column not present → skipped


/* Q9 — Fasting blood glucose > 126 */
SELECT *
FROM diabetes_healthcare
WHERE fasting_blood_glucose > 126;


/* Q10 — Top 10 oldest patients */
SELECT *
FROM diabetes_healthcare
ORDER BY age DESC
LIMIT 10;



/* =========================================================
INTERMEDIATE LEVEL — Clinical & Risk Insights
========================================================= */

/* Q11 — % patients with poor glycemic control */
SELECT 
ROUND(100.0 * SUM(CASE WHEN glycemic_control_status='Poor' THEN 1 ELSE 0 END)/COUNT(*),2)
AS poor_control_pct
FROM diabetes_healthcare;


/* Q12 — Avg HbA1c by BMI category */
SELECT bmi_category, AVG(hba1c)
FROM diabetes_healthcare
GROUP BY bmi_category;


/* Q13 — Countries with highest avg HbA1c */
SELECT country, AVG(hba1c) AS avg_hba1c
FROM diabetes_healthcare
GROUP BY country
ORDER BY avg_hba1c DESC;


/* Q14 — Hypertension vs glycemic control */
SELECT has_hypertension, glycemic_control_status, COUNT(*)
FROM diabetes_healthcare
GROUP BY has_hypertension, glycemic_control_status;


/* Q15 — Avg BP per region */
SELECT region,
AVG(bp_systolic) AS avg_sys,
AVG(bp_diastolic) AS avg_dia
FROM diabetes_healthcare
GROUP BY region;


/* Q16 — Avg adherence by income group */
SELECT income_group, AVG(medication_adherence_rate)
FROM diabetes_healthcare
GROUP BY income_group;


/* Q17 — High-risk patients */
SELECT *
FROM diabetes_healthcare
WHERE bmi_category='Obese'
AND glycemic_control_status='Poor'
AND has_hypertension='Yes';


/* Q18 — Avg treatment cost per country */
SELECT country, AVG(treatment_cost_usd)
FROM diabetes_healthcare
GROUP BY country;


/* Q19 — Rank regions by avg treatment cost */
SELECT region,
AVG(treatment_cost_usd) AS avg_cost,
RANK() OVER (ORDER BY AVG(treatment_cost_usd) DESC) AS cost_rank
FROM diabetes_healthcare
GROUP BY region;


/* Q20 — Correlation indicators */
SELECT
SUM(CASE WHEN bmi>=30 AND hba1c>=7 THEN 1 ELSE 0 END) AS high_bmi_high_hba1c,
SUM(CASE WHEN medication_adherence_rate<60 
AND glycemic_control_status='Poor' THEN 1 ELSE 0 END) AS low_adherence_poor_control
FROM diabetes_healthcare;



/* =========================================================
ADVANCED LEVEL — Decision & Policy Insights
========================================================= */

/* Q21 — Region with highest poor control proportion */
SELECT region,
AVG(CASE WHEN glycemic_control_status='Poor' THEN 1 ELSE 0 END) AS poor_rate
FROM diabetes_healthcare
GROUP BY region
ORDER BY poor_rate DESC;


/* Q22 — Cost comparison by control status */
SELECT glycemic_control_status,
AVG(treatment_cost_usd)
FROM diabetes_healthcare
GROUP BY glycemic_control_status;


/* Q23 — Top 5 burden countries */
SELECT country,
AVG(treatment_cost_usd)*COUNT(*) AS burden
FROM diabetes_healthcare
GROUP BY country
ORDER BY burden DESC
LIMIT 5;


/* Q24 — Monthly HbA1c trend */
SELECT year_month, AVG(hba1c)
FROM diabetes_healthcare
GROUP BY year_month
ORDER BY year_month;


/* Q25 — Yearly cost trend */
SELECT year, AVG(treatment_cost_usd)
FROM diabetes_healthcare
GROUP BY year
ORDER BY year;


/* Q26 — Urgent intervention list */
SELECT *
FROM diabetes_healthcare
WHERE hba1c>8
AND medication_adherence_rate<50;


/* Q27 — Risk score ranking */
SELECT *,
(CASE WHEN bmi_category='Obese' THEN 1 ELSE 0 END
 + CASE WHEN has_hypertension='Yes' THEN 1 ELSE 0 END
 + CASE WHEN hba1c>7 THEN 1 ELSE 0 END) AS risk_score
FROM diabetes_healthcare
ORDER BY risk_score DESC;


/* Q28 — Countries needing intervention */
SELECT country,
AVG(medication_adherence_rate) AS avg_adherence,
AVG(CASE WHEN glycemic_control_status='Poor' THEN 1 ELSE 0 END) AS poor_rate
FROM diabetes_healthcare
GROUP BY country
HAVING AVG(medication_adherence_rate)<60
AND AVG(CASE WHEN glycemic_control_status='Poor' THEN 1 ELSE 0 END)>0.5;


/* Q29 — Control comparison by income */
SELECT income_group,
AVG(CASE WHEN glycemic_control_status='Controlled' THEN 1 ELSE 0 END) AS control_rate
FROM diabetes_healthcare
GROUP BY income_group;


/* Q30 — Obesity vs poor control by region */
SELECT region,
AVG(CASE WHEN bmi_category='Obese' AND glycemic_control_status='Poor' THEN 1 ELSE 0 END) AS alignment_rate
FROM diabetes_healthcare
GROUP BY region;



/* =========================================================
BUSINESS & HEALTHCARE DECISION INSIGHTS
========================================================= */

/* Q31 — Education funding priority countries */
SELECT country,
AVG(medication_adherence_rate) AS adherence,
AVG(hba1c) AS avg_hba1c,
AVG(CASE WHEN bmi_category='Obese' THEN 1 ELSE 0 END) AS obesity_rate
FROM diabetes_healthcare
GROUP BY country
ORDER BY adherence ASC, avg_hba1c DESC;


/* Q32 — Hypertension screening priority */
SELECT region,
AVG(CASE WHEN has_hypertension='Yes' THEN 1 ELSE 0 END) AS hypertension_rate
FROM diabetes_healthcare
GROUP BY region
ORDER BY hypertension_rate DESC;


/* Q33 — Highest spending income group */
SELECT income_group,
AVG(treatment_cost_usd)
FROM diabetes_healthcare
GROUP BY income_group
ORDER BY AVG(treatment_cost_usd) DESC;


/* Q34 — Cost vs control effectiveness */
SELECT glycemic_control_status,
AVG(treatment_cost_usd) AS avg_cost
FROM diabetes_healthcare
GROUP BY glycemic_control_status;


/* Q35 — Worst outcomes per dollar */
SELECT region,
AVG(hba1c)/AVG(treatment_cost_usd) AS outcome_per_dollar
FROM diabetes_healthcare
GROUP BY region
ORDER BY outcome_per_dollar DESC;


/* =========================================================
EXECUTIVE INSIGHT 1
% Patients With Poor Glycemic Control
Business Meaning:
Shows scale of diabetes mismanagement
========================================================= */

SELECT
COUNT(*) FILTER (WHERE glycemic_control_status='Poor') AS poor_control_count,
COUNT(*) AS total_patients,
ROUND(
    100.0 * COUNT(*) FILTER (WHERE glycemic_control_status='Poor')
    / COUNT(*),
2) AS poor_control_percent
FROM diabetes_healthcare;



/* =========================================================
EXECUTIVE INSIGHT 2
High-Risk Patient Cluster
(Obese + Hypertension + HbA1c > 7)
Business Meaning:
Identifies population driving complications & cost
========================================================= */

SELECT
COUNT(*) AS high_risk_patients,
ROUND(
    100.0 * COUNT(*) /
    (SELECT COUNT(*) FROM diabetes_healthcare),
2) AS high_risk_percent
FROM diabetes_healthcare
WHERE bmi_category='Obese'
AND has_hypertension='Yes'
AND hba1c>7;



/* =========================================================
EXECUTIVE INSIGHT 3
Cost vs Outcomes Comparison
Business Meaning:
Tests if higher spending improves control
========================================================= */

SELECT
glycemic_control_status,
AVG(treatment_cost_usd) AS avg_treatment_cost
FROM diabetes_healthcare
GROUP BY glycemic_control_status
ORDER BY avg_treatment_cost DESC;



/* =========================================================
EXECUTIVE INSIGHT 4
Regional Disparities
Business Meaning:
Highlights inequality in cost burden
========================================================= */

SELECT
region,
AVG(treatment_cost_usd) AS avg_cost,
AVG(hba1c) AS avg_hba1c
FROM diabetes_healthcare
GROUP BY region
ORDER BY avg_cost DESC;



/* =========================================================
EXECUTIVE INSIGHT 5
Intervention Priority Patients
(HbA1c > 8 AND Adherence < 50%)
Business Meaning:
Immediate clinical escalation candidates
========================================================= */

SELECT
patient_id,
region,
hba1c,
medication_adherence_rate
FROM diabetes_healthcare
WHERE hba1c > 8
AND medication_adherence_rate < 50;

/* =========================================================
INSIGHT 1 — % Poor Glycemic Control
Business Meaning:
Measures scale of diabetes mismanagement
========================================================= */

SELECT
COUNT(*) FILTER (WHERE glycemic_control_status='Poor') AS poor_control_count,
COUNT(*) AS total_patients,
ROUND(
    100.0 * COUNT(*) FILTER (WHERE glycemic_control_status='Poor')
    / COUNT(*),
2) AS poor_control_percent
FROM diabetes_healthcare;



/* =========================================================
INSIGHT 2 — High HbA1c Prevalence (HbA1c ≥ 7)
Business Meaning:
Identifies patients at elevated complication risk
========================================================= */

SELECT
COUNT(*) AS high_hba1c_patients,
ROUND(
    100.0 * COUNT(*) /
    (SELECT COUNT(*) FROM diabetes_healthcare),
2) AS high_hba1c_percent
FROM diabetes_healthcare
WHERE hba1c >= 7;



/* =========================================================
INSIGHT 3 — Obesity Distribution
Business Meaning:
Shows weight-related diabetes risk profile
========================================================= */

SELECT
bmi_category,
COUNT(*) AS patient_count,
ROUND(
    100.0 * COUNT(*) /
    SUM(COUNT(*)) OVER (),
2) AS percent_distribution
FROM diabetes_healthcare
GROUP BY bmi_category
ORDER BY patient_count DESC;



/* =========================================================
INSIGHT 4 — Hypertension Prevalence
Business Meaning:
Measures cardiovascular risk burden
========================================================= */

SELECT
has_hypertension,
COUNT(*) AS patient_count,
ROUND(
    100.0 * COUNT(*) /
    SUM(COUNT(*)) OVER (),
2) AS hypertension_percent
FROM diabetes_healthcare
GROUP BY has_hypertension;



/* =========================================================
HIGH-RISK CLUSTER — OVERVIEW
Definition:
Obese + Hypertension + Poor Glycemic Control

Purpose:
Measure size of high-risk population
========================================================= */

SELECT
COUNT(*) AS high_risk_patients,
(SELECT COUNT(*) FROM diabetes_healthcare) AS total_patients,
ROUND(
    100.0 * COUNT(*) /
    (SELECT COUNT(*) FROM diabetes_healthcare),
2) AS high_risk_percent
FROM diabetes_healthcare
WHERE bmi_category = 'Obese'
AND has_hypertension = 'Yes'
AND glycemic_control_status = 'Poor';



/* =========================================================
HIGH-RISK CLUSTER — REGIONAL DISTRIBUTION
Purpose:
Identify geographic concentration of risk
========================================================= */

SELECT
region,
COUNT(*) AS high_risk_patients,
ROUND(
    100.0 * COUNT(*) /
    SUM(COUNT(*)) OVER (),
2) AS regional_share_percent
FROM diabetes_healthcare
WHERE bmi_category = 'Obese'
AND has_hypertension = 'Yes'
AND glycemic_control_status = 'Poor'
GROUP BY region
ORDER BY high_risk_patients DESC;

