-- Run once in a schema where you can create tables.
-- Both CREATE statements fail safely if the project tables already exist.
BEGIN;

CREATE TABLE t_petr_koudelka_project_SQL_primary_final AS
WITH wages AS (
    SELECT
        p.payroll_year AS year,
        p.industry_branch_code AS industry_code,
        b.name AS industry,
        avg(p.value::numeric) AS monthly_wage_czk,
        count(p.value) AS observations
    FROM czechia_payroll p
    LEFT JOIN czechia_payroll_industry_branch b
        ON p.industry_branch_code = b.code
    WHERE
        p.value_type_code = 5958
        AND p.calculation_code = 200
        AND p.unit_code = 200
    GROUP BY p.payroll_year, p.industry_branch_code, b.name
    HAVING count(DISTINCT p.payroll_quarter) = 4 AND count(p.value) = 4
),
prices AS (
    SELECT
        date_part('year', p.date_from)::int AS year,
        p.category_code,
        c.name AS food,
        c.price_value AS quantity,
        c.price_unit AS unit,
        avg(p.value::numeric) AS price_czk,
        count(p.value) AS observations
    FROM czechia_price p
    JOIN czechia_price_category c
        ON p.category_code = c.code
    WHERE p.region_code IS NULL AND p.value > 0
    GROUP BY date_part('year', p.date_from), p.category_code, c.name, c.price_value, c.price_unit
),
common_years AS (
    SELECT year FROM wages WHERE industry_code IS NULL
    INTERSECT
    SELECT year FROM prices
)
-- Separate series keep the number of foods from affecting wage averages.
SELECT
    year,
    CASE WHEN industry_code IS NULL THEN 'national_wage' ELSE 'industry_wage' END AS series,
    industry_code, industry, monthly_wage_czk,
    NULL AS category_code, NULL AS food, NULL AS quantity, NULL AS unit, NULL AS price_czk,
    observations
FROM wages
WHERE year IN (SELECT year FROM common_years)
UNION ALL
SELECT
    year, 'food_price', NULL, NULL, NULL,
    category_code, food, quantity, unit, price_czk, observations
FROM prices
WHERE year IN (SELECT year FROM common_years);

CREATE TABLE t_petr_koudelka_project_SQL_secondary_final AS
WITH years AS (
    SELECT DISTINCT year
    FROM t_petr_koudelka_project_SQL_primary_final
)
SELECT
    c.country, y.year, e.gdp, e.gini, e.population
FROM countries c
CROSS JOIN years y
LEFT JOIN economies e
    ON c.country = e.country AND y.year = e.year
WHERE c.continent = 'Europe';

COMMIT;
