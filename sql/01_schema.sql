CREATE TABLE admissions (
name VARCHAR(100),
age INT,
gender VARCHAR(10),
blood_type VARCHAR(5),
medical_condition VARCHAR(50),
date_of_admission DATE,
doctor VARCHAR(100),
hospital VARCHAR(150),
insurance_provider VARCHAR(50),
billing_amount NUMERIC(12,2),
room_number INT,
admission_type VARCHAR(20),
discharge_date DATE,
medication VARCHAR(50),
test_results VARCHAR(20),
length_of_stay INT,
admission_month VARCHAR(7),
admission_year INT,
age_group VARCHAR(10)
);

SELECT * FROM admissions
LIMIT 5;

SELECT MIN(date_of_admission), MAX(date_of_admission) FROM admissions;

SELECT COUNT(*) FROM admissions;