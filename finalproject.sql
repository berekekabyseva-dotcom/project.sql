#1
SELECT 
    t.ID_client,
    -- Средний чек за весь период
    SUM(t.Sum_payment) / COUNT(DISTINCT t.Id_check) AS avg_check,
    -- Средняя сумма покупок за месяц
    SUM(t.Sum_payment) / 13 AS avg_monthly_spend,
    -- Всего операций за год
    COUNT(DISTINCT t.Id_check) AS total_operations
FROM transactions t
JOIN (
    -- ищем клиентов, которые покупали каждый месяц из 13
    SELECT ID_client
    FROM transactions
    WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
    GROUP BY ID_client
    HAVING COUNT(DISTINCT DATE_FORMAT(date_new, '%Y-%m')) = 13
) AS loyal_clients ON t.ID_client = loyal_clients.ID_client
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY t.ID_client;


#2
SELECT 
    DATE_FORMAT(t.date_new, '%Y-%m') AS tx_month,
    -- a) 
    SUM(t.Sum_payment) / COUNT(DISTINCT t.Id_check) AS avg_check_monthly,
    -- b) 
    COUNT(DISTINCT t.Id_check) AS operations_count_monthly,
    -- c) 
    COUNT(DISTINCT t.ID_client) AS active_clients_monthly,
    -- d) 
    (COUNT(DISTINCT t.Id_check) / year_totals.total_ops_yearly) * 100 AS pct_of_yearly_operations,
    -- d) 
    (SUM(t.Sum_payment) / year_totals.total_sum_yearly) * 100 AS pct_of_yearly_sum
FROM transactions t
CROSS JOIN (
    SELECT 
        COUNT(DISTINCT Id_check) AS total_ops_yearly,
        SUM(Sum_payment) AS total_sum_yearly
    FROM transactions
    WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
) AS year_totals
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY 
    DATE_FORMAT(t.date_new, '%Y-%m'), 
    year_totals.total_ops_yearly, 
    year_totals.total_sum_yearly
ORDER BY tx_month;

#2e
SELECT 
    DATE_FORMAT(t.date_new, '%Y-%m') AS tx_month,
    CASE WHEN c.Gender IS NULL OR c.Gender = '' THEN 'NA' 
        ELSE c.Gender 
    END AS gender_group,
    
    (COUNT(DISTINCT t.Id_check) / monthly_totals.total_ops_month) * 100 AS pct_of_monthly_operations,
    
    (SUM(t.Sum_payment) / monthly_totals.total_sum_month) * 100 AS pct_of_monthly_spend
FROM transactions t
LEFT JOIN customers c ON t.ID_client = c.Id_client

JOIN (
    SELECT 
        DATE_FORMAT(date_new, '%Y-%m') AS tx_month,
        COUNT(DISTINCT Id_check) AS total_ops_month,
        SUM(Sum_payment) AS total_sum_month
    FROM transactions
    WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
    GROUP BY DATE_FORMAT(date_new, '%Y-%m')
) AS monthly_totals ON DATE_FORMAT(t.date_new, '%Y-%m') = monthly_totals.tx_month
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY 
    DATE_FORMAT(t.date_new, '%Y-%m'),
    CASE WHEN c.Gender IS NULL OR c.Gender = '' THEN 'NA' ELSE c.Gender END, 
    monthly_totals.total_ops_month, 
    monthly_totals.total_sum_month
ORDER BY tx_month, gender_group;

#3
SELECT 
    CASE 
        WHEN c.Age IS NULL THEN 'No Info'
        WHEN c.Age < 20 THEN '0-19'
        WHEN c.Age < 30 THEN '20-29'
        WHEN c.Age < 40 THEN '30-39'
        WHEN c.Age < 50 THEN '40-49'
        WHEN c.Age < 60 THEN '50-59'
        WHEN c.Age < 70 THEN '60-69'
        ELSE '70+' 
    END AS age_group,
    
    YEAR(t.date_new) AS tx_year,
    QUARTER(t.date_new) AS tx_quarter,
    
    SUM(t.Sum_payment) AS quarter_sum_amount,
    COUNT(DISTINCT t.Id_check) AS quarter_operations_count,
    
    (COUNT(DISTINCT t.Id_check) / quarter_totals.total_ops_quarter) * 100 AS pct_quarter_operations,
    (SUM(t.Sum_payment) / quarter_totals.total_sum_quarter) * 100 AS pct_quarter_sum
FROM transactions t
LEFT JOIN customers c ON t.ID_client = c.Id_client

-- подзапрос считает общие итоги года и квартала отдельно
JOIN (
    SELECT 
        YEAR(date_new) AS sub_year,
        QUARTER(date_new) AS sub_quarter,
        COUNT(DISTINCT Id_check) AS total_ops_quarter,
        SUM(Sum_payment) AS total_sum_quarter
    FROM transactions
    WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
    GROUP BY YEAR(date_new), QUARTER(date_new)
) AS quarter_totals 
  ON YEAR(t.date_new) = quarter_totals.sub_year 
  AND QUARTER(t.date_new) = quarter_totals.sub_quarter

WHERE t.date_new BETWEEN '2015-06-01' AND '2016-06-01'

GROUP BY age_group, tx_year, tx_quarter, quarter_totals.total_ops_quarter, quarter_totals.total_sum_quarter
ORDER BY age_group, tx_year, tx_quarter;


 
