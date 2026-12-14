-- Q1. Which industries experienced a decrease in gross monthly wages?
WITH wages AS (
    SELECT
        year, industry_code, industry, monthly_wage_czk,
        lag(year) OVER (PARTITION BY industry_code ORDER BY year) AS previous_year,
        lag(monthly_wage_czk) OVER (PARTITION BY industry_code ORDER BY year) AS previous_wage
    FROM t_petr_koudelka_project_SQL_primary_final
    WHERE series = 'industry_wage'
)
SELECT
    industry_code, industry, year,
    round(previous_wage, 2) AS previous_czk,
    round(monthly_wage_czk, 2) AS current_czk,
    round(100 * (monthly_wage_czk / previous_wage - 1), 3) AS growth_pct,
    CASE
        WHEN monthly_wage_czk < previous_wage THEN 'fall'
        WHEN monthly_wage_czk > previous_wage THEN 'rise'
        ELSE 'unchanged'
    END AS direction
FROM wages
WHERE year = previous_year + 1 AND previous_wage > 0
ORDER BY industry_code, year;
