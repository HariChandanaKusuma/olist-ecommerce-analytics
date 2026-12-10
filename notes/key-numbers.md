# Key Numbers Log (Olist project)

One place for every important number: what it is, the value, how it was checked, and the day.
Add a row each time we compute something we may quote later (README, interview, dashboard).

## Row counts (SQL, verified)
| Table | Rows | Check | Day |
|---|---|---|---|
| orders | 99,441 | wc −1 + Excel | D6 |
| customers | 99,441 | wc −1 | D6 |
| order_items | 112,650 | wc −1 | D6 |
| sellers | 3,095 | wc −1 + Excel D3 | D6 |
| category_translation | 71 → **73** (2 added) | wc + INSERT | D6/D7 |
| products | 32,951 | wc −1 | D6 |
| order_payments | 103,886 | wc −1 | D7 |
| order_reviews | 99,224 | CSV reader (wc 104,720 is wrong: multi-line text) | D7 |
| geolocation | 1,000,163 | wc −1 | D7 |

## Data quality facts
| Fact | Value | Day |
|---|---|---|
| Sellers with lost leading zero in zip (Excel) | 1,027 | D3 |
| Products with blank category | 610 | D4 |
| Categories missing from translation (products) | 2 (13 products) → fixed | D4/D7 |
| Delivered orders with no delivery date | 8 | D2 |
| review_ids linked to >1 order | 789 | D7 |
| Orders with >1 review | 547 (202 changed score) | D7 |
| Orders with >1 payment row | 2,961 | D7 |
| geolocation exact duplicate rows | ~261,831 | D7 |
| Zip prefixes in geolocation / customer prefixes missing from it | 19,015 / 157 | D7 |
| Foreign keys | 7 | D7 |
| Distinct order statuses | 8 | D8 |
| Orders still in progress (not delivered/canceled/unavailable) | 1,729 (2016 → Sep 2018) | D8 |
| Furniture categories (`moveis`) | 6 | D8 |
| Payment types total / in 2nd+ payments | 5 / 4 (not `not_defined`) | D8 |
| Orders purchased in Nov 2017 | 7,544 (`>=` 1 Nov, `<` 1 Dec) | D8 |
| `not_defined` payment rows | 3 (all 0.00) | D9 |

## Metrics (fill in as we compute them in SQL)
| Metric | Value | Definition / filter | Day |
|---|---|---|---|
| Late delivery % (Excel, after checks) | 6.8% | late delivered ÷ all delivered | D4 |
| GMV | **R$ 13,494,400.74** | sum(order_items.price), INNER JOIN orders, excl. canceled + unavailable, no freight | D9 |
| Orders in GMV | **98,199** | COUNT(DISTINCT order_id), same filter | D9 |
| AOV | **R$ 137.42** | GMV ÷ distinct orders (a mean; median likely lower) | D9 |
| Total paid (order_payments, all) | R$ 16,008,872.12 | sum(payment_value); ≠ GMV (freight, canceled, interest) | D9 |
| Avg / min / max payment row | 154.10 / 0.00 / 13,664.08 | order_payments | D9 |
| Credit card share of money paid | 12.54M of 16.0M (~78%) | GROUP BY payment_type | D9 |
| Voucher share of 2nd+ payment rows | 4,154 of 4,526 (~92%) | WHERE payment_sequential >= 2 | D9 |
| Orders with > 10 payment rows | 29 (max 29 payments, all vouchers) | HAVING COUNT(*) > 10 | D9 |
| order_items ⋈ orders rows | 112,650 (= order_items) | INNER JOIN on order_id | D9 |
| Top seller by GMV (100+ orders) | `4869f7a5…` 1,131 orders · R$229,237.63 · AOV 202.69 | excl. canceled + unavailable | D10 |
| Seller #2 vs #3 | 358 orders, AOV R$622 vs 1,804 orders, AOV R$111 (similar GMV ~R$200k+) | same | D10 |
| orders LEFT JOIN order_items rows | 113,425 (= 112,650 + 775) | COUNT(*) | D10 |
| Orders with no items | **775**: unavailable 603 · canceled 164 · created 5 · invoiced 2 · shipped 1 | LEFT JOIN + IS NULL | D10 |
| RIGHT / FULL JOIN rows | 112,650 (= INNER) / 113,425 (= LEFT); 0 items without an order (FK) | COUNT(*) | D10 |
| Sum of price, all order_items (no filter) | R$13,591,643.70 | order_items alone | D10 |
| Fan-out demo: order_items ⋈ order_payments | 117,601 rows · R$14,209,115.34 → **+R$617,471.64 fake (~4.5%)** | many × many join | D10 |
| Items per price band | budget (<100) 72,165 (64%) · standard (100–499.99) 37,246 (33%) · premium (500+) 3,239 (3%) = 112,650 | order_items, CASE WHEN | D11 |
| GMV per price band | standard R$6,856,277.49 (51%) · budget R$3,684,301.36 (27%) · premium R$2,953,821.89 (22%) = R$13,494,400.74 | GMV filter; order counts overlap (98,767 vs 98,199) | D11 |
| Products with no category | 610 → would rank in the top 18 of ~73 categories (18 categories have 600+ products) | COALESCE(…, 'unknown') | D11 |
| Top category by products | cama_mesa_banho 3,029 · esporte_lazer 2,867 · moveis_decoracao 2,657 | products | D11 |
| Share of orders delivered | **97.02%** (96,478 / 99,441); integer division gives 0 | all orders, incl. recent ones still in transit | D11 |
| Orders per year | 2016: 329 (Sep–Dec) · 2017: 45,101 (12 months, ≈3,760/month) · 2018: 54,011 (Jan–Aug, ≈6,750/month) | EXTRACT(YEAR) | D11 |
| **Q1 GMV by month** | 20 months (2017-01 → 2018-08). Peak **Nov 2017** (Black Friday). 2017-01 R$120,098.27 · 2018-04 R$993,592.98 (6,919 orders) → 2018-08 R$848,860.10 (6,421 orders) | GMV filter + half-open date range | D11 |
| Apr → Aug 2018 drop | orders −7%, AOV ≈143.60 → ≈132.20 (−8%) → both fell | GMV = orders × AOV | D11 |
| States with 5,000+ orders | SP 41,746 (42%) · RJ 12,852 · MG 11,635 · RS 5,466 · PR 5,045 | all orders, orders ⋈ customers | D12 |
| % of GMV per price band | standard 50.8% · budget 27.3% · premium 21.9% = 100 | subquery / CTE, GMV filter | D12 |
| GMV by category with INNER JOIN to translation | R$13,315,828.19 → **R$178,572.55 lost** (≈1.3%) = items of the 610 NULL-category products | lost rows | D12 |
| **Q2 GMV by category** (LEFT JOIN + COALESCE, adds up to R$13,494,400.74) | 1 health_beauty R$1,255,695.13 (8,800 orders) · 2 watches_gifts R$1,198,185.21 (5,604) · 3 bed_bath_table R$1,035,964.06 (9,399) · 4 sports_leisure R$979,740.92 (7,673) · 5 computers_accessories R$904,322.02 (6,654) · unknown R$178,572.55 | GMV filter; order counts overlap across categories | D12 |
| GMV per order: watches_gifts vs bed_bath_table | ≈R$214 vs ≈R$110 (value vs volume) | GMV ÷ distinct orders | D12 |
| Top 5 sellers by GMV | R$229,237.63 · 222,776.05 · 200,326.12 · 192,842.13 · 187,923.89 (no ties → ROW_NUMBER = RANK = DENSE_RANK) | CTE + window, GMV filter | D13 |
| State × category groups | 1,393 rows | GROUP BY state, category | D13 |
| **#1 category per state** (27 rows, no ties) | SP bed_bath_table R$477,794.20 · RJ watches_gifts R$183,931.50 · MG health_beauty R$157,433.32 · RS bed_bath_table R$60,270.74 · PR watches_gifts R$59,859.04 … AC sports_leisure R$1,677.46 · RR sports_leisure R$1,350.60 | 2 CTEs + DENSE_RANK PARTITION BY state | D13 |
| Sellers with sales | **3,053** (vs 3,095 in the sellers table) → top 10% ≈ 305 sellers | GMV filter, GROUP BY seller | D13 |
| **Q3 seller concentration** | 3,053 active sellers · top 10% = 305 sellers · R$9,099,258.41 = **67.4% of GMV** (3,095 registered → 10% would be 309) | 2 CTEs + ROW_NUMBER + subqueries, GMV filter | D14 |
| **Q1 MoM growth** (2017-01 → 2018-08) | biggest % jump Feb 2017 **+104.0%** (R$120,098 → R$244,959, small base) · Nov 2017 **+52.1%** (R$660,180 → R$1,003,862, +R$344k) · Mar 2017 +50.4% · May 2017 +42.2% | LAG in a CTE | D14 |
| Running GMV, 20 trend months | total **R$13,449,529.68** (≈R$45k below all-time GMV = excluded 2016 + Sep/Oct 2018) · passed **R$5M in Nov 2017** | SUM() OVER (ORDER BY month) | D14 |
| **Q4 late delivery %** (SQL) | 96,470 delivered · 6,534 late · **6.77%** (Excel D4: 6.8% ✅) | delivered + date not null; CAST to DATE, delivered > estimated | D14 |
| Late % by state (27 states) | worst AL **21.4%** (85 / 397) · MA 17.4% · SE 15.2% · RJ 12.1% (**1,495 late**, 12,350 delivered) · SP 4.5% (1,820 / 40,494) · best AM 2.8% | SUM(CASE) per state; late + on_time = delivered | D14 |
| **Q6 repeat customers** | 94,983 customers (customer_unique_id) · 2,887 with 2+ orders = **3.0%** (97% buy once) | COUNT(DISTINCT order_id), GMV filter | D14 |
| Top customers by GMV | #1 R$13,440.00 (1 order) · #2 R$7,388.00 (2 orders) · #3 R$7,160.00 (1 order) · 9 of top 10 bought once | same CTE, ORDER BY gmv DESC | D14 |
| **Q5 reviews: late vs on-time** | late 6,409 orders · **2.3 ⭐** · 62.4% 1–2 stars · on-time 89,944 · **4.3 ⭐** · 9.3% 1–2 stars (96,353 order-review rows) | orders ⋈ order_reviews, CASE label | D14 |
| Correlation: delivery days vs stars | **r = −0.33** (moderate) | CORR(delivered − purchase date, score) | D14 |
| Correlation: days vs promise vs stars | **r = −0.27** (weaker; stars drop like a cliff once late, not a line) | CORR(delivered − estimated date, score) | D14 |
| **Q8 credit card instalments** | paid at once 25,457 · avg R$95.87 · R$2.44M · 2–5: 35,211 · R$147.55 · R$5.20M · 6+: 16,127 · **R$304.21** · R$4.91M → 76,795 payments, R$12.54M (= D9 ✅) | order_payments, credit_card, CASE bands | D14 |
| Late % proved in Excel (dashboard `data` sheet) | SUM delivered 96,470 · SUM late 6,534 · **6.77%** = SQL ✅ | state table from Task 29, Total row | D15 |
| Top 3 categories share of GMV | 1.26M + 1.20M + 1.04M = R$3.49M ÷ R$13.49M = **26%** | Q2 results ÷ total GMV | D15 |
| GMV growth Jan 2017 → 2018 | R$120k → ~R$850–990k/month ≈ **7×**, flat in 2018 | Q1 monthly GMV | D15 |
| Dashboard KPI cards | GMV R$13.5M · Orders 98,199 · AOV R$137.42 · Repeat 3.0% · Late 6.77% | check: 13,494,400.74 ÷ 98,199 = 137.42 | D15 |
| Reviews fan-out (Task 35) | joining order_reviews directly → R$13,554,195.31 = **+R$59,794.57 fake GMV** (orders with 2+ reviews) | fixed: review CTE, one row per order | D16 |
| Dashboard data (Task 35) | **98,199 rows · R$13,494,400.74** ✅ · cols month, year, state, gmv, late 1/0/blank, review | `sql/12_dashboard_data.sql` → `data/clean/dashboard_data.csv` | D16 |
| Dashboard pivots (Excel, D16) | GMV 20 full months **R$13,449,529.68** (= D14) · late **6.773%** (= Q4) · review on time **4.3** · late **2.3** · **not delivered 1.8** · KPIs 13,494,400.74 / 98,199 / 137.42 / 6.8% / 4.1 | pivots on `dashboard_data`, slicers State + Year | D16 |
