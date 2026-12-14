# What a Czech wage could buy, 2006–2018

A gross monthly wage bought about **110 kg more bread or 264 more litres of milk** in 2018 than in 2006. Purchasing power improved for these two foods even though wages fell in some industries in individual years.

## Data preparation and checks

The [build script](sql/01_build.sql) uses the intersection of years with national wage and price data. The ENGETO snapshot provided 13 common years. The first annual change is available in 2007.

| Series | How the annual figure was obtained | Rows |
|---|---|---:|
| National wages | Mean of four quarterly gross monthly wages across the economy | 13 |
| Industry wages | Same calculation for each of 19 industries | 247 |
| Food prices | Mean of national quotes by category and measurement start year | 342 |
| European indicators | 48 European countries and territories across 13 years | 624 |

The payroll code lists identify gross monthly wages (5958), full-time equivalents (calculation 200) and CZK (unit 200). The national series has a missing industry code by design. Using it avoids giving a small industry the same weight as a large one.

The price calculation uses 7,217 national observations with no region code. Each observation has equal weight within a category and year. Sampling frequency ranges from 1 to 50 quotes per year, so a seasonal product can reflect just one measurement. White wine (212101) appears only in 2015–2018. It contributes three annual changes to question 3. Questions 4 and 5 use the 26 categories present in every year.

The [checks](sql/07_checks.sql) found no duplicate series keys or country-year pairs and no missing required measures or labels in the 602 primary rows. Of 624 European rows, 76 lack GDP, 163 lack Gini and 39 lack population. These counts overlap. For example, Monaco lacks all 13 Gini values and the Vatican lacks all three indicators throughout. Czech data cover all 13 years. Missing entries remain NULL.

## 1. Did every industry see wages rise each year?

**No.** Of 228 [industry comparisons](sql/02_wages.sql), 203 showed increases and 25 showed decreases. Only manufacturing (C), health and social work (Q) and other services (S) recorded increases every year. Mining and quarrying (B) recorded four declines. The largest percentage fall was in finance and insurance (K) in 2013, from CZK 50,800.50 to CZK 46,316.50, down 8.83%.

## 2. How much bread or milk could one wage buy?

The [purchase calculation](sql/03_affordability.sql) divides one national gross monthly wage by the unrounded price per kg of caraway bread (111301) or litre of pasteurised semi-skimmed milk (114201). Each purchase uses the entire wage separately.

| Year | Wage (CZK) | Bread (CZK/kg) | Bread (kg) | Milk (CZK/litre) | Milk (litres) |
|---|---:|---:|---:|---:|---:|
| 2006 | 19,536 | 16.1234 | 1,211.6551 | 14.4380 | 1,353.0960 |
| 2018 | 32,043 | 24.2383 | 1,321.9968 | 19.8192 | 1,616.7683 |

For whole units, the limits were 1,211 kg or 1,353 litres in 2006 and 1,321 kg or 1,616 litres in 2018. Rounding the 2018 bread quantity to two decimals would overstate the whole kilograms affordable by one.

## 3. Which category had the lowest average annual price growth?

[Annual percentage changes](sql/04_food_growth.sql) averaged **−1.918% for granulated sugar** (118101), the lowest result, followed by tomatoes at −0.740%. Among categories with positive growth, yellow bananas (116103) rose most slowly at **0.810%**. Each of these averages covers 12 consecutive annual changes.

## 4. Did food price growth exceed wage growth by more than 10 percentage points?

**No.** The [largest gap](sql/05_food_vs_wages.sql) was 5.23 percentage points in 2013. The basket rose 5.10% while wages fell 0.13%. In 2017 food prices rose by more than 10%, but wages also rose by 6.74%.

The basket buys one listed quantity of each of the 26 continuously observed categories. More expensive items therefore have a larger effect on its cost. The gap subtracts wage growth from basket growth before rounding.

| Year | GDP growth (%) | Wage growth (%) | Basket growth (%) | Gap (pp) |
|---|---:|---:|---:|---:|
| 2007 | 5.57 | 7.22 | 6.76 | -0.46 |
| 2008 | 2.69 | 7.85 | 6.18 | -1.67 |
| 2009 | -4.66 | 3.37 | -6.41 | -9.78 |
| 2010 | 2.43 | 2.16 | 1.94 | -0.22 |
| 2011 | 1.76 | 2.49 | 3.35 | 0.86 |
| 2012 | -0.79 | 2.50 | 6.73 | 4.23 |
| 2013 | -0.05 | -0.13 | 5.10 | 5.23 |
| 2014 | 2.26 | 2.91 | 0.74 | -2.18 |
| 2015 | 5.39 | 3.19 | -2.91 | -6.10 |
| 2016 | 2.54 | 4.42 | -1.42 | -5.84 |
| 2017 | 5.17 | 6.74 | 10.12 | 3.38 |
| 2018 | 3.20 | 8.16 | 2.08 | -6.08 |

## 5. Did faster GDP growth coincide with faster wage or food price growth?

[The GDP comparison](sql/06_gdp.sql) splits years at the mean Czech GDP growth rate of 2.13% using the unrounded threshold. It pairs each year with the next calendar year when available. The final year, 2018, has no following observation.

| GDP growth group | Years | Mean wage growth | Mean food growth | Following years | Mean next wage growth | Mean next food growth |
|---|---:|---:|---:|---:|---:|---:|
| Above average | 8 | 5.33% | 2.94% | 7 | 5.17% | 1.57% |
| At or below average | 4 | 2.06% | 2.19% | 4 | 1.86% | 3.63% |

**Wage growth was stronger in both comparisons** for years with above-average GDP growth. Food price growth was slightly stronger in the same year, but the pattern reversed in the following year. In 2015, for example, GDP grew by 5.39% while the basket became cheaper that year and again in 2016. Twelve annual comparisons provide limited evidence and cannot establish causation.
