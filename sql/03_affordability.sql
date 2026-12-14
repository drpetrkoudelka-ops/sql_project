-- Q2. Compare the first and last years with national wages and both foods.
WITH purchases AS (
    SELECT
        p.year, p.category_code, p.food, p.unit, w.monthly_wage_czk,
        p.price_czk / p.quantity AS unit_price_czk
    FROM t_petr_koudelka_project_SQL_primary_final p
    JOIN t_petr_koudelka_project_SQL_primary_final w
        ON p.year = w.year AND w.series = 'national_wage'
    WHERE p.category_code IN (111301, 114201) AND p.quantity > 0
),
years AS (
    SELECT year
    FROM purchases
    GROUP BY year
    HAVING count(DISTINCT category_code) = 2
)
SELECT
    year, food, unit,
    round(monthly_wage_czk, 2) AS wage_czk,
    round(unit_price_czk, 4) AS unit_price_czk,
    round(monthly_wage_czk / unit_price_czk, 4) AS affordable_quantity,
    floor(monthly_wage_czk / unit_price_czk) AS whole_units
FROM purchases
WHERE year = (SELECT min(year) FROM years) OR year = (SELECT max(year) FROM years)
ORDER BY year, category_code;
