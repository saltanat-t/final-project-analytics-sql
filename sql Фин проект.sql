-- 1. Клиенты с непрерывной историей за год
-- 2. Средняя сумма чека в месяц
-- 3. Среднее количество операций в месяц
-- 4. Среднее количество клиентов в месяц
-- 5. Доля операций от общего количества операций за год
-- 6. Доля суммы операций каждого месяца от общей суммы за год
-- 7. Процентное соотношение M/F/NA по месяцам + доля затрат
-- 8. Возрастные группы клиентов (шаг 10 лет)
-- 9. Поквартальный анализ возрастных групп

-- 1
SELECT t.ID_client,
COUNT(DISTINCT DATE_FORMAT(t.date_new,'%Y-%m')) AS active_months,
ROUND(AVG(t.Sum_payment),2) AS avg_check,
ROUND(SUM(t.Sum_payment)/12,2) AS avg_month_sum,
COUNT(*) AS total_operations
FROM transactions t
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY t.ID_client
HAVING active_months = 12;


-- 2
SELECT DATE_FORMAT(date_new,'%Y-%m') AS month,
ROUND(AVG(Sum_payment),2) AS avg_check
FROM transactions
GROUP BY month
ORDER BY month;


-- 3
SELECT DATE_FORMAT(date_new,'%Y-%m') AS month,
COUNT(*) AS operations_count
FROM transactions
GROUP BY month
ORDER BY month;


-- 4
SELECT DATE_FORMAT(date_new,'%Y-%m') AS month,
COUNT(DISTINCT ID_client) AS unique_clients
FROM transactions
GROUP BY month
ORDER BY month;


-- 5
SELECT DATE_FORMAT(date_new,'%Y-%m') AS month,
COUNT(*) AS operations_count,
ROUND(COUNT(*)*100.0/(SELECT COUNT(*) FROM transactions),2) AS percent_operations
FROM transactions
GROUP BY month
ORDER BY month;


-- 6
SELECT DATE_FORMAT(date_new,'%Y-%m') AS month,
ROUND(SUM(Sum_payment),2) AS month_sum,
ROUND(SUM(Sum_payment)*100.0/(SELECT SUM(Sum_payment) FROM transactions),2) AS percent_sum
FROM transactions
GROUP BY month
ORDER BY month;


-- 7
SELECT DATE_FORMAT(t.date_new,'%Y-%m') AS month,
COALESCE(c.Gender,'NA') AS gender,
COUNT(DISTINCT t.ID_client) AS clients,
ROUND(SUM(t.Sum_payment),2) AS total_sum,
ROUND(
SUM(t.Sum_payment)*100.0/
SUM(SUM(t.Sum_payment)) OVER(PARTITION BY DATE_FORMAT(t.date_new,'%Y-%m')),2
) AS percent_sum
FROM transactions t
LEFT JOIN customers c
ON t.ID_client=c.Id_client
GROUP BY month,gender
ORDER BY month,gender;


-- 8
SELECT
CASE
WHEN c.Age IS NULL THEN 'NO AGE INFO'
WHEN c.Age BETWEEN 0 AND 9 THEN '0-9'
WHEN c.Age BETWEEN 10 AND 19 THEN '10-19'
WHEN c.Age BETWEEN 20 AND 29 THEN '20-29'
WHEN c.Age BETWEEN 30 AND 39 THEN '30-39'
WHEN c.Age BETWEEN 40 AND 49 THEN '40-49'
WHEN c.Age BETWEEN 50 AND 59 THEN '50-59'
ELSE '60+'
END AS age_group,
COUNT(*) AS operations_count,
ROUND(SUM(t.Sum_payment),2) AS total_sum,
ROUND(AVG(t.Sum_payment),2) AS avg_check
FROM transactions t
LEFT JOIN customers c
ON t.ID_client=c.Id_client
GROUP BY age_group
ORDER BY age_group;


-- 9
SELECT
CONCAT(YEAR(t.date_new),'-Q',QUARTER(t.date_new)) AS quarter,
CASE
WHEN c.Age IS NULL THEN 'NO AGE INFO'
WHEN c.Age BETWEEN 0 AND 9 THEN '0-9'
WHEN c.Age BETWEEN 10 AND 19 THEN '10-19'
WHEN c.Age BETWEEN 20 AND 29 THEN '20-29'
WHEN c.Age BETWEEN 30 AND 39 THEN '30-39'
WHEN c.Age BETWEEN 40 AND 49 THEN '40-49'
WHEN c.Age BETWEEN 50 AND 59 THEN '50-59'
ELSE '60+'
END AS age_group,
COUNT(*) AS operations_count,
ROUND(SUM(t.Sum_payment),2) AS total_sum,
ROUND(AVG(t.Sum_payment),2) AS avg_check
FROM transactions t
LEFT JOIN customers c
ON t.ID_client=c.Id_client
GROUP BY quarter,age_group
ORDER BY quarter,age_group;




