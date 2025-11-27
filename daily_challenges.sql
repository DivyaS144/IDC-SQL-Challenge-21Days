-- DAY 1 : List all the unique hospital services available.
select distinct service from services_weekly;

-- DAY 2 : Find all patients admitted to the ‘Surgery’ service with a satisfaction score below 70, 
-- showing their patient ID, name, age, and satisfaction score.
select patient_id, name, age, satisfaction 
from patients
where service = 'Surgery'
and satisfaction < 70;

-- DAY 3 : Retrieve the top 5 weeks with the highest patient refusals across all services, 
-- showing week, service, patients_refused, and patients_request.
SELECT 
	week,
	service,
	patients_refused,
	patients_request
FROM services_weekly
ORDER BY patients_refused DESC
LIMIT 5;

-- DAY 4 : Find the 3rd to 7th highest patient satisfaction scores from the patients table, 
-- showing patient ID, name, service, and satisfaction.
SELECT 
	patient_id,
	name,
	service,
	satisfaction
FROM patients
ORDER BY satisfaction DESC
LIMIT 5 OFFSET 2;

-- DAY 5 : Calculate the total number of patients admitted, total patients refused, 
-- and the average satisfaction across all services and weeks (rounded to 2 decimal places).
SELECT
	SUM(patients_admitted) AS Total_patients_admitted,
	SUM(patients_refused) AS Total_patient_refused,
	ROUND(AVG(patient_satisfaction), 2) AS Avg_patient_satisfaction
FROM services_weekly; 

-- DAY 6 : Question: For each hospital service, calculate the total number of patients admitted, 
-- total patients refused, and the admission rate (percentage of requests that were admitted). 
-- Order by admission rate descending.
SELECT 
    service,
    SUM(patients_admitted) AS total_admitted,
    SUM(patients_refused) AS total_refused,
    ROUND((SUM(patients_admitted) / SUM(patients_request)) * 100, 2) AS admission_rate_percentage
FROM 
    services_weekly
GROUP BY 
    service
ORDER BY 
    admission_rate_percentage DESC;
 
-- DAY 7 : Identify services that refused more than 100 patients in total 
-- and had an average patient satisfaction below 80. 
-- Show service name, total refused, and average satisfaction. 
select service, 
	sum(patients_refused) as total_patients_refused, 
    avg(patient_satisfaction) as average_satisfction_score
from services_weekly
	group by service 
    having sum(patients_refused) > 100 and avg(patient_satisfaction) < 80;

-- DAY 8 :  Create a patient summary that shows patient_id, full name in uppercase, 
-- service in lowercase, age category (if age >= 65 then 'Senior', if age >= 18 then 'Adult', else 'Minor'), 
-- and name length. Only show patients whose name length is greater than 10 characters. 
select 
	patient_id,
    upper(name) as NAME,
    lower(service) as SERVICE,
    CASE
		WHEN age >= 65 THEN 'Senior'
		WHEN age >= 18 THEN 'Adult'
		ELSE 'Minor'
	END AS AGE_CATEGORY ,  
    length(name) as LENGTH
from patients
where length(name) > 10;

-- DAY 9 :  Calculate the average length of stay (in days) for each service, 
-- showing only services where the average stay is more than 7 days. 
-- Also show the count of patients and order by average stay descending. 
SELECT 
    service,
    AVG(DATEDIFF(departure_date, arrival_date)) AS avg_stay,
    COUNT(patient_id) AS patient_count
FROM patients
GROUP BY service
HAVING AVG(DATEDIFF(departure_date, arrival_date)) > 7
ORDER BY avg_stay DESC;

-- DAY 10: Create a service performance report showing service name, total patients admitted, 
-- and a performance category based on the following: 
-- 'Excellent' if avg satisfaction >= 85, 'Good' if >= 75, 'Fair' if >= 65, 
-- otherwise 'Needs Improvement'. Order by average satisfaction descending. 
SELECT
    service,
    SUM(patients_admitted) AS total_admitted,
    AVG(patient_satisfaction) AS avg_satisfaction,
    CASE
        WHEN AVG(patient_satisfaction) >= 85 THEN 'Excellent'
        WHEN AVG(patient_satisfaction) >= 75 THEN 'Good'
        WHEN AVG(patient_satisfaction) >= 65 THEN 'Fair'
        ELSE 'Needs Improvement'
    END AS performance_category
FROM services_weekly
GROUP BY service
ORDER BY avg_satisfaction DESC;

-- DAY 11: Find all unique combinations of service and event type from the services_weekly table 
-- where events are not null or none, along with the count of occurrences for each combination. 
-- Order by count descending. 
SELECT 
    service,
    event,
    COUNT(*) AS event_count
FROM services_weekly
WHERE event IS NOT NULL
  AND event <> 'none'
GROUP BY service, event
ORDER BY event_count DESC;

-- DAY 12: Analyze the event impact by comparing weeks with events vs weeks without events. 
-- Show: event status ('With Event' or 'No Event'), count of weeks, average patient satisfaction, and average staff morale. 
-- Order by average patient satisfaction descending. 
SELECT
    CASE
        WHEN event IS NULL OR event = '' OR event = 'none'
            THEN 'No Event'
        ELSE 'With Event'
    END AS event_status,
    
    COUNT(DISTINCT week) AS week_count,
    AVG(patient_satisfaction) AS avg_satisfaction,
    AVG(staff_morale) AS avg_morale

FROM services_weekly
GROUP BY event_status
ORDER BY avg_satisfaction DESC;

-- DAY 13: Question: Create a comprehensive report showing patient_id, patient name, age, service, 
-- and the total number of staff members available in their service. 
-- Only include patients from services that have more than 5 staff members. 
-- Order by number of staff descending, then by patient name. 
-- DAY 13: 
SELECT 
    p.patient_id, p.name AS patient_name, p.age, p.service, 
    COUNT(s.staff_id) AS total_staff
FROM patients p
INNER JOIN staff s ON p.service = s.service
GROUP BY 
    p.patient_id,
    p.name,
    p.age,
    p.service
HAVING COUNT(s.staff_id) > 5
ORDER BY total_staff DESC, patient_name ASC;

-- DAY 14: Question: Create a staff utilisation report showing all staff members (staff_id, staff_name, role, service) 
-- and the count of weeks they were present (from staff_schedule). Include staff members even if they have no schedule records. 
-- Order by weeks present descending.  
-- DAY 14: 
SELECT 
    s.staff_id,
    s.staff_name,
    s.role,
    s.service,
    COUNT(sc.present) AS weeks_present
FROM staff AS s
LEFT JOIN staff_schedule AS sc
    ON s.staff_id = sc.staff_id
GROUP BY 
    s.staff_id,
    s.staff_name,
    s.role,
    s.service
ORDER BY weeks_present DESC, s.staff_name;

-- DAY 15:  Create a comprehensive service analysis report for week 20 showing: 
-- service name, total patients admitted that week, total patients refused, average patient satisfaction, 
-- count of staff assigned to service, and count of staff present that week. 
-- Order by patients admitted descending. alter.
-- DAY 15: 
SELECT 
    sw.service,
    SUM(sw.patients_admitted) AS total_admitted,
    SUM(sw.patients_refused) AS total_refused,
    AVG(sw.patient_satisfaction) AS avg_satisfaction,
    COUNT(DISTINCT st.staff_id) AS staff_assigned,
    COUNT(DISTINCT CASE WHEN ss.present = 1 THEN ss.staff_id END) AS staff_present
FROM services_weekly sw
LEFT JOIN staff st 
    ON sw.service = st.service
LEFT JOIN staff_schedule ss
    ON st.staff_id = ss.staff_id 
       AND sw.week = ss.week
WHERE sw.week = 20
GROUP BY sw.service
ORDER BY total_admitted DESC;

-- DAY 16: Question: Find all patients who were admitted to services that 
-- had at least one week where patients were refused AND the average patient 
-- satisfaction for that service was below the overall hospital average satisfaction. 
-- Show patient_id, name, service, and their personal satisfaction score. 
-- DAY 16: 
SELECT 
    patient_id,
    name,
    service,
    satisfaction
FROM patients
WHERE service IN (
        -- Subquery 1: Services that had at least one week with patients refused
        SELECT service
        FROM services_weekly
        WHERE patients_refused > 0
        GROUP BY service
    )
  AND service IN (
        -- Subquery 2: Services with avg satisfaction < overall avg satisfaction
        SELECT service
        FROM services_weekly
        GROUP BY service
        HAVING AVG(patient_satisfaction) < (
                SELECT AVG(patient_satisfaction)
                FROM services_weekly
            )
    );

-- DAY 17: Create a report showing each service with: service name, total patients admitted, 
-- the difference between their total admissions and the average admissions across all services, 
-- and a rank indicator ('Above Average', 'Average', 'Below Average'). 
-- Order by total patients admitted descending. 
-- DAY 17: 
SELECT
    service,
    total_admissions,
    total_admissions - overall_avg AS admission_difference,
    CASE
        WHEN total_admissions > overall_avg THEN 'Above Average'
        WHEN total_admissions = overall_avg THEN 'Average'
        ELSE 'Below Average'
    END AS rank_indicator
FROM (
    -- Subquery to calculate total admissions per service
    SELECT 
        service,
        SUM(patients_admitted) AS total_admissions
    FROM services_weekly
    GROUP BY service
) AS service_stats,
(
    -- Subquery to calculate overall average admissions across services
    SELECT AVG(service_total) AS overall_avg
    FROM (
        SELECT SUM(patients_admitted) AS service_total
        FROM services_weekly
        GROUP BY service
    ) AS t
) AS avg_stats
ORDER BY total_admissions DESC;
 
-- DAY 18: Create a comprehensive personnel and patient list showing: 
-- identifier (patient_id or staff_id), full name, type ('Patient' or 'Staff'), and associated service. 
-- Include only those in 'surgery' or 'emergency' services. 
-- Order by type, then service, then name. 
-- DAY 18:
SELECT 
    patient_id AS identifier,
    name AS full_name,
    'Patient' AS type,
    service
FROM patients
WHERE service IN ('surgery', 'emergency')

UNION ALL

SELECT
    staff_id AS identifier,
    staff_name AS full_name,
    'Staff' AS type,
    service
FROM staff
WHERE service IN ('surgery', 'emergency')
ORDER BY type, service, full_name;
  
-- DAY 19: For each service, rank the weeks by patient satisfaction score (highest first). 
-- Show service, week, patient_satisfaction, patients_admitted, and the rank. 
-- Include only the top 3 weeks per service.  
WITH ranked_weeks AS (
    SELECT 
        service,
        week,
        patient_satisfaction,
        patients_admitted,
        RANK() OVER (
            PARTITION BY service 
            ORDER BY patient_satisfaction DESC
        ) AS satisfaction_rank
    FROM services_weekly
)
SELECT *
FROM ranked_weeks
WHERE satisfaction_rank <= 3
ORDER BY service, satisfaction_rank;
 
-- DAY 20: Create a trend analysis showing for each service and week: 
-- week number, patients_admitted, running total of patients admitted (cumulative), 3-week moving average of patient satisfaction 
-- (current week and 2 prior weeks), and the difference between current week admissions and the service average. 
-- Filter for weeks 10-20 only
SELECT
    service,
    week,
    patients_admitted,

    -- Running total of patients admitted (cumulative)
    SUM(patients_admitted) OVER (
        PARTITION BY service
        ORDER BY week
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_admitted,

    -- 3-week moving average of patient satisfaction
    AVG(patient_satisfaction) OVER (
        PARTITION BY service
        ORDER BY week
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS moving_avg_satisfaction,

    -- Difference between current week’s admissions and service average
    patients_admitted
      - AVG(patients_admitted) OVER (PARTITION BY service)
      AS diff_from_service_avg

FROM services_weekly
WHERE week BETWEEN 10 AND 20
ORDER BY service, week;
 
-- DAY 21: Create a comprehensive hospital performance dashboard using CTEs. Calculate: 
-- 1) Service-level metrics (total admissions, refusals, avg satisfaction), 
-- 2) Staff metrics per service (total staff, avg weeks present), 
-- 3) Patient demographics per service (avg age, count). 
-- Then combine all three CTEs to create a final report showing service name, all calculated metrics, 
-- and an overall performance score (weighted average of admission rate and satisfaction). 
-- Order by performance score descending.
WITH service_metrics AS (
    SELECT
        service,
        SUM(patients_admitted) AS total_admissions,
        SUM(patients_refused) AS total_refusals,
        AVG(patient_satisfaction) AS avg_satisfaction
    FROM services_weekly
    GROUP BY service
),

staff_metrics AS (
    SELECT
        s.service,
        COUNT(DISTINCT s.staff_id) AS total_staff,
        AVG(present_weeks) AS avg_weeks_present
    FROM staff s
    LEFT JOIN (
        SELECT 
            staff_id,
            COUNT(CASE WHEN present = 1 THEN 1 END) AS present_weeks
        FROM staff_schedule
        GROUP BY staff_id
    ) ss ON s.staff_id = ss.staff_id
    GROUP BY s.service
),

patient_metrics AS (
    SELECT
        service,
        AVG(age) AS avg_age,
        COUNT(patient_id) AS patient_count
    FROM patients
    GROUP BY service
)

SELECT
    sm.service,
    sm.total_admissions,
    sm.total_refusals,
    sm.avg_satisfaction,
    st.total_staff,
    st.avg_weeks_present,
    pm.avg_age,
    pm.patient_count,
    (
        (sm.total_admissions * 0.6) +
        (sm.avg_satisfaction * 0.4)
    ) AS performance_score
FROM service_metrics sm
LEFT JOIN staff_metrics st ON sm.service = st.service
LEFT JOIN patient_metrics pm ON sm.service = pm.service
ORDER BY performance_score DESC;
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 



