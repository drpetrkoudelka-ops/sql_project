-- Q4. Compare the same set of food categories every year.
WITH basket AS (
    SELECT category_code
    FROM t_petr_koudelka_project_SQL_primary_final
    WHERE series = 'food_price'
    GROUP BY category_code
    HAVING count(DISTINCT year) = (
        SELECT count(DISTINCT year) FROM t_petr_koudelka_project_SQL_primary_final
    )
),
prices AS (
    SELECT year, sum(price_czk) AS basket_czk
    FROM t_petr_koudelka_project_SQL_primary_final
    WHERE category_code IN (SELECT category_code FROM basket)
    GROUP BY year
),
annual AS (
    SELECT
        p.year, p.basket_czk, w.monthly_wage_czk,
        lag(p.year) OVER (ORDER BY p.year) AS previous_year,
        lag(p.basket_czk) OVER (ORDER BY p.year) AS previous_cost,
        lag(w.monthly_wage_czk) OVER (ORDER BY p.year) AS previous_wage
    FROM prices p
    JOIN t_petr_koudelka_project_SQL_primary_final w
        ON p.year = w.year AND w.series = 'national_wage'
),
rates AS (
    SELECT
        year,
        100 * (basket_czk / previous_cost - 1) AS food_growth,
        100 * (monthly_wage_czk / previous_wage - 1) AS wage_growth
    FROM annual
    WHERE year = previous_year + 1 AND previous_cost > 0 AND previous_wage > 0
)
SELECT
    year,
    round(food_growth, 2) AS food_growth_pct,
    round(wage_growth, 2) AS wage_growth_pct,
    round(food_growth - wage_growth, 2) AS gap_pp,
    CASE WHEN food_growth - wage_growth > 10 THEN 1 ELSE 0 END AS above_10_pp
FROM rates
ORDER BY year;
