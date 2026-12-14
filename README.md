# Food affordability in Czechia

Petr Koudelka · ENGETO Data Academy · PostgreSQL

How much bread and milk could a gross monthly wage buy? This project compares Czech wages by industry, national food prices and GDP. A second table gives the European context for the same years.

[Read the findings and data quality report](REPORT.md) for all five research questions, annual results and missing values.

## Run the analysis

Use a PostgreSQL connection with read access to the ENGETO course data and permission to create tables in your working schema. In DBeaver, select the correct database and schema. Run each file as a SQL script, in order. The build uses a transaction, so run the full file from `BEGIN` through `COMMIT`. If a target already exists, roll back and use a fresh working schema.

| File | Output |
|---|---|
| [01_build.sql](sql/01_build.sql) | Both project tables |
| [02_wages.sql](sql/02_wages.sql) | Annual wage changes for each industry |
| [03_affordability.sql](sql/03_affordability.sql) | Litres of milk and kilograms of bread at both endpoints |
| [04_food_growth.sql](sql/04_food_growth.sql) | Average annual price changes by category |
| [05_food_vs_wages.sql](sql/05_food_vs_wages.sql) | Difference in growth rates and the 10 percentage point threshold |
| [06_gdp.sql](sql/06_gdp.sql) | GDP, wage and food price growth in the same and following years |
| [07_checks.sql](sql/07_checks.sql) | Coverage, duplicates and missing data |

## Data model

The build reads Czech Statistical Office data supplied through ENGETO in `czechia_payroll`, `czechia_payroll_industry_branch`, `czechia_price` and `czechia_price_category`. The two global sources are `countries` and `economies`. The source tables are read only throughout this project.

### t_petr_koudelka_project_SQL_primary_final

Each row describes one series in one year. Filter by `series` before calculating statistics.

| Series | One row per year for | Measure |
|---|---|---|
| `national_wage` | Czechia | Mean gross monthly wage in CZK |
| `industry_wage` | Industry code | Mean gross monthly wage in CZK |
| `food_price` | Food category code | Mean national price in CZK for the reported quantity and unit |

The table includes only years shared by national wages and food prices. Annual wage estimates average four quarterly values. National wages come directly from the national series. Annual food prices average positive national observations by the start year of each measurement. The observation count shows differences in sampling frequency. A blank wage field on a price row is intentional, as is a blank food field on a wage row.

### t_petr_koudelka_project_SQL_secondary_final

Each European country in the course directory receives a row for every shared year. A left join brings in GDP, Gini and population, preserving missing observations as NULL. Czechia is included for the GDP comparison.

## Interpretation

All monetary changes are nominal. The purchase calculation spends one gross monthly wage on a single product. Actual household purchasing decisions also depend on taxes, essential expenses and family size.

The food basket contains one quoted quantity of every category observed in all common years. Its cost measures the same purchase each year. It does not represent actual expenditure weights or official inflation. Annual growth compares adjacent calendar years. Calculations use unrounded values, with rounding applied to the displayed results.
