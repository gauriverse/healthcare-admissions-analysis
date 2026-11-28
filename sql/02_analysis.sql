-- Q1: What are the overall headline numbers?

SELECT
COUNT(*) AS total_admissions,
ROUND(SUM(billing_amount),0) AS total_revenue,
ROUND(AVG(billing_amount),0) AS avg_bill,
ROUND(avg(length_of_stay),1) AS avg_length_of_stay
FROM admissions;


-- Q2: Which conditions bring the most admissions and revenue, and what share is that?

SELECT 
medical_condition, 
COUNT(*) AS admissions,
ROUND(SUM(billing_amount), 0) AS revenue,
ROUND(AVG(billing_amount), 0) AS avg_bill,
ROUND(100.0 * SUM(billing_amount) / SUM(SUM(billing_amount)) OVER (), 2) AS revenue_share_pct
FROM admissions
GROUP BY medical_condition
ORDER BY revenue DESC;


-- Q3: Which insurers generate the most revenue and have above-average bills?

SELECT
insurance_provider,
COUNT(*) AS admissions,
ROUND(SUM(billing_amount), 0) AS revenue,
ROUND(AVG(billing_amount), 0) AS avg_bill
FROM admissions
GROUP BY insurance_provider
HAVING AVG(billing_amount) > (SELECT AVG(billing_amount) FROM admissions)
ORDER BY avg_bill DESC;


-- Q4: Which age groups are costliest?
SELECT
CASE
WHEN age < 18 THEN '13-17'
WHEN age BETWEEN 18 AND 35 THEN '18-35'
WHEN age BETWEEN 36 AND 50 THEN '36-50'
WHEN age BETWEEN 51 AND 65 THEN '51-65'
ELSE '65+'
END AS age_band,
COUNT(*) AS admissions,
ROUND(AVG(billing_amount), 0) AS avg_bill,
ROUND(AVG(length_of_stay), 1) AS avg_los
FROM admissions
GROUP BY age_band
ORDER BY MIN(age);

-- Q5: How do monthly admissions and revenue change over time?
WITH monthly AS (
SELECT
admission_month,
COUNT(*) AS admissions,
ROUND(SUM(billing_amount), 0) AS revenue
FROM admissions
WHERE admission_month NOT IN ('2019-05', '2024-05')
GROUP BY admission_month
)
SELECT
admission_month,
admissions,
revenue,
LAG(admissions) OVER (ORDER BY admission_month) AS prev_admissions,
ROUND(100.0 * (admissions - LAG(admissions) OVER (ORDER BY admission_month))
/ LAG(admissions) OVER (ORDER BY admission_month), 1) AS mom_change_pct,
SUM(revenue) OVER (ORDER BY admission_month) AS running_revenue
FROM monthly
ORDER BY admission_month;


-- Q6: For the 10 busiest hospitals, which condition is most common?
WITH top_hospitals AS (
SELECT hospital FROM admissions
GROUP BY hospital ORDER BY COUNT(*) DESC LIMIT 10
),
ranked AS (
SELECT
a.hospital,
a.medical_condition,
COUNT(*) AS admissions,
RANK() OVER (PARTITION BY a.hospital ORDER BY COUNT(*) DESC) AS rnk
FROM admissions a
JOIN top_hospitals t ON a.hospital = t.hospital
GROUP BY a.hospital, a.medical_condition
)
SELECT hospital, medical_condition, admissions
FROM ranked
WHERE rnk = 1
ORDER BY admissions DESC;


-- Q7: What share of each condition's tests come back abnormal?
SELECT
medical_condition,
COUNT(*) AS tests,
ROUND(100.0 * SUM(CASE WHEN test_results = 'Abnormal' THEN 1 ELSE 0 END) / COUNT(*), 1) AS abnormal_pct,
ROUND(100.0 * SUM(CASE WHEN test_results = 'Normal' THEN 1 ELSE 0 END) / COUNT(*), 1) AS normal_pct,
ROUND(100.0 * SUM(CASE WHEN test_results = 'Inconclusive' THEN 1 ELSE 0 END) / COUNT(*), 1) AS inconclusive_pct
FROM admissions
GROUP BY medical_condition
ORDER BY abnormal_pct DESC;

