-- Q5. Compare GDP growth with wage and food price growth in years t and t+1.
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
),
gdp AS (
    SELECT
        s.year,
        100 * (s.gdp::numeric / p.gdp::numeric - 1) AS gdp_growth
    FROM t_petr_koudelka_project_SQL_secondary_final s
    LEFT JOIN t_petr_koudelka_project_SQL_secondary_final p
        ON s.country = p.country AND s.year = p.year + 1 AND p.gdp > 0
    WHERE s.country IN ('Czech Republic', 'Czechia')
),
comparisons AS (
    SELECT
        r.year, g.gdp_growth, r.wage_growth, r.food_growth,
        n.wage_growth AS next_wage_growth,
        n.food_growth AS next_food_growth,
        avg(g.gdp_growth) OVER () AS mean_gdp_growth
    FROM rates r
    LEFT JOIN gdp g ON r.year = g.year
    LEFT JOIN rates n ON n.year = r.year + 1
),
grouped_rates AS (
    SELECT
        *,
        CASE
            WHEN gdp_growth > mean_gdp_growth THEN 'above average'
            WHEN gdp_growth IS NOT NULL THEN 'at or below average'
        END AS gdp_group
    FROM comparisons
)
SELECT
    year,
    round(gdp_growth, 2) AS gdp_growth_pct,
    round(wage_growth, 2) AS wage_growth_pct,
    round(food_growth, 2) AS food_growth_pct,
    round(next_wage_growth, 2) AS next_wage_growth_pct,
    round(next_food_growth, 2) AS next_food_growth_pct,
    gdp_group,
    round(avg(wage_growth) OVER (PARTITION BY gdp_group), 2) AS group_wage_pct,
    round(avg(food_growth) OVER (PARTITION BY gdp_group), 2) AS group_food_pct,
    round(avg(next_wage_growth) OVER (PARTITION BY gdp_group), 2) AS group_next_wage_pct,
    round(avg(next_food_growth) OVER (PARTITION BY gdp_group), 2) AS group_next_food_pct
FROM grouped_rates
ORDER BY year;
