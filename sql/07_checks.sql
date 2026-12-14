-- Review the coverage of all three series and the number of source observations.
SELECT
    series, year, count(1) AS rows_in_year,
    min(observations) AS min_observations, max(observations) AS max_observations
FROM t_petr_koudelka_project_SQL_primary_final
GROUP BY series, year
ORDER BY series, year;

-- The next three checks should each return zero rows.
SELECT year, series, industry_code, category_code, count(1)
FROM t_petr_koudelka_project_SQL_primary_final
GROUP BY year, series, industry_code, category_code
HAVING count(1) > 1;

SELECT *
FROM t_petr_koudelka_project_SQL_primary_final
WHERE (series = 'industry_wage' AND industry IS NULL)
    OR (series IN ('industry_wage', 'national_wage')
        AND (monthly_wage_czk IS NULL OR monthly_wage_czk <= 0))
    OR (series = 'food_price'
        AND (food IS NULL OR price_czk IS NULL OR quantity IS NULL OR quantity <= 0 OR unit IS NULL));

SELECT country, year, count(1)
FROM t_petr_koudelka_project_SQL_secondary_final
GROUP BY country, year
HAVING count(1) > 1;

-- Preserve missing values and report the gaps by country.
SELECT
    country, count(1) AS years,
    count(1) - count(gdp) AS missing_gdp,
    count(1) - count(gini) AS missing_gini,
    count(1) - count(population) AS missing_population
FROM t_petr_koudelka_project_SQL_secondary_final
GROUP BY country
ORDER BY country;
