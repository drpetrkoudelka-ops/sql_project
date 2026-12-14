-- Q3. Rank categories by the arithmetic mean of consecutive annual percentage changes.
WITH prices AS (
    SELECT
        category_code, food, year, price_czk,
        lag(year) OVER (PARTITION BY category_code ORDER BY year) AS previous_year,
        lag(price_czk) OVER (PARTITION BY category_code ORDER BY year) AS previous_price
    FROM t_petr_koudelka_project_SQL_primary_final
    WHERE series = 'food_price'
),
growth AS (
    SELECT
        category_code, food,
        min(previous_year) AS first_year, max(year) AS last_year,
        count(1) AS annual_changes,
        avg(100 * (price_czk / previous_price - 1)) AS avg_growth
    FROM prices
    WHERE year = previous_year + 1 AND previous_price > 0
    GROUP BY category_code, food
)
SELECT
    category_code, food, first_year, last_year, annual_changes,
    round(avg_growth, 3) AS average_growth_pct
FROM growth
ORDER BY avg_growth, category_code;
