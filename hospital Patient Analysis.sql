--   1. Hospital Patient Analysis
CREATE TABLE public.hospital_patient_analysis (
    patient_name VARCHAR(150),
    age INT,
    gender VARCHAR(20),
    blood_type VARCHAR(10),
    medical_condition VARCHAR(50),
    admission_date DATE,
    doctor VARCHAR(150),
    hospital VARCHAR(200),
    insurance_provider VARCHAR(100),
    billing_amount NUMERIC(12,2),
    room_number INT,
    admission_type VARCHAR(30),
    discharge_date DATE,
    medication VARCHAR(100),
    test_results VARCHAR(30)
);

select * from public.hospital_patient_analysis;

copy public.hospital_patient_analysis 
FROM 'C:\Project_Dataset\MedicalHealthcare Industry\healthcare_dataset.csv'
DELIMITER ','
CSV HEADER;

-- counting the total values
SELECT COUNT(*) AS total_records
FROM public.hospital_patient_analysis; 

-- checking missing values 
SELECT
    COUNT(*) FILTER (WHERE "patient_name" IS NULL) AS missing_names,
    COUNT(*) FILTER (WHERE "age" IS NULL) AS missing_age,
    COUNT(*) FILTER (WHERE "medical_condition" IS NULL) AS missing_condition,
    COUNT(*) FILTER (WHERE "admission_date" IS NULL) AS missing_admission_date,
    COUNT(*) FILTER (WHERE "discharge_date" IS NULL) AS missing_discharge_date,
    COUNT(*) FILTER (WHERE "billing_amount" IS NULL) AS missing_billing
FROM public.hospital_patient_analysis; 

-- Remove duplicate records 
-- creating a backup table 
CREATE TABLE public.hospital_patient_backup AS
SELECT *
FROM public.hospital_patient_analysis;

-- creating a cleaned table without exact duplicate rows 
DROP TABLE IF EXISTS public.hospital_patient_clean;

CREATE TABLE public.hospital_patient_clean AS
SELECT DISTINCT *
FROM public.hospital_patient_analysis;
-- removing duplicate records 
SELECT
    (SELECT COUNT(*) FROM public.hospital_patient_analysis) AS original_records,
    (SELECT COUNT(*) FROM public.hospital_patient_clean) AS cleaned_records,
    (SELECT COUNT(*) FROM public.hospital_patient_analysis)
    -
    (SELECT COUNT(*) FROM public.hospital_patient_clean) AS removed_duplicates;

select * from public.hospital_patient_clean; 
-- check negative billing amounts 
SELECT *
FROM public.hospital_patient_clean
WHERE "billing_amount" < 0;

SELECT
    ROUND(AVG("billing_amount"), 2) AS average_valid_billing
FROM public.hospital_patient_clean
WHERE "billing_amount" >= 0;

-- Total admissions 
SELECT COUNT(*) AS total_admissions
FROM public.hospital_patient_clean;

-- Average patient age
SELECT ROUND(AVG("age"), 2) AS average_age
FROM public.hospital_patient_clean;

-- Total and average billing
SELECT
    ROUND(SUM("billing_amount"), 2) AS total_billing,
    ROUND(AVG("billing_amount"), 2) AS average_billing
FROM public.hospital_patient_clean
WHERE "billing_amount" >= 0;

-- Average length of stay 
SELECT
    ROUND(
        AVG("discharge_date" - "admission_date"),
        2
    ) AS average_length_of_stay
FROM public.hospital_patient_clean;

-- Patients by gender

SELECT
    "gender",
    COUNT(*) AS total_admissions
FROM public.hospital_patient_clean
GROUP BY "gender"
ORDER BY total_admissions DESC;

-- Admissions by medical condition
SELECT
    "medical_condition",
    COUNT(*) AS total_admissions
FROM public.hospital_patient_clean
GROUP BY "medical_condition"
ORDER BY total_admissions DESC;

-- Admissions by admission type
SELECT
    "admission_type",
    COUNT(*) AS total_admissions
FROM public.hospital_patient_clean
GROUP BY "admission_type"
ORDER BY total_admissions DESC;

-- Average billing by medical condition
SELECT
    "medical_condition",
    ROUND(AVG("billing_amount"), 2) AS average_billing
FROM public.hospital_patient_clean
WHERE "billing_amount" >= 0
GROUP BY "medical_condition"
ORDER BY average_billing DESC;

-- Average length of stay by condition 
SELECT
    "medical_condition",
    ROUND(
        AVG("discharge_date" - "admission_date"),
        2
    ) AS average_length_of_stay
FROM public.hospital_patient_clean
GROUP BY "medical_condition"
ORDER BY average_length_of_stay DESC;

-- Admissions by insurance provider
SELECT
    "insurance_provider",
    COUNT(*) AS total_admissions,
    ROUND(SUM("billing_amount"), 2) AS total_billing,
    ROUND(AVG("billing_amount"), 2) AS average_billing
FROM public.hospital_patient_clean
WHERE "billing_amount" >= 0
GROUP BY "insurance_provider"
ORDER BY total_admissions DESC;

-- Test-result distribution
SELECT
    "test_results",
    COUNT(*) AS total_tests,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(),
        2
    ) AS percentage
FROM public.hospital_patient_clean
GROUP BY "test_results"
ORDER BY total_tests DESC;

-- Medication usage
SELECT
    "medication",
    COUNT(*) AS medication_count
FROM public.hospital_patient_clean
GROUP BY "medication"
ORDER BY medication_count DESC;

-- Monthly admission trend
SELECT
    DATE_TRUNC('month', "admission_date")::DATE AS admission_month,
    COUNT(*) AS total_admissions
FROM public.hospital_patient_clean
GROUP BY DATE_TRUNC('month', "admission_date")
ORDER BY admission_month;

-- Yearly admission trend
SELECT
    EXTRACT(YEAR FROM "admission_date")::INT AS admission_year,
    COUNT(*) AS total_admissions
FROM public.hospital_patient_clean
GROUP BY EXTRACT(YEAR FROM "admission_date")
ORDER BY admission_year;

-- Age-group analysis
SELECT
    CASE
        WHEN "age" < 18 THEN 'Under 18'
        WHEN "age" BETWEEN 18 AND 30 THEN '18-30'
        WHEN "age" BETWEEN 31 AND 45 THEN '31-45'
        WHEN "age" BETWEEN 46 AND 60 THEN '46-60'
        ELSE '60+'
    END AS age_group,
    COUNT(*) AS total_admissions
FROM public.hospital_patient_clean
GROUP BY age_group
ORDER BY MIN("age");

-- Abnormal test-result rate by CONDITIONAL
SELECT
    "medical_condition",
    COUNT(*) As total_tests,
    COUNT(*) FILTER (
        WHERE "test_results" = 'abnormal'
    ) AS abnormal_tests,
   ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE "test_results" = 'abnormal'
        ) / COUNT(*),
        2
    ) AS abnormal_test_percentage
FROM public.hospital_patient_clean
GROUP BY "medical_condition"
ORDER BY abnormal_test_percentage DESC;

-- Emergency admission rate
SELECT
    COUNT(*) FILTER (
        WHERE "admission_type" = 'Emergency'
    ) AS emergency_admissions,
    COUNT(*) AS total_admissions,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE "admission_type" = 'Emergency'
       ) / COUNT(*),
        2
    ) AS emergency_admission_rate
FROM pubLic.hospital_patient_clean;


select * from public.hospital_patient_clean;








 