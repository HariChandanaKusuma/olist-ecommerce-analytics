# Olist E-commerce Analytics (Excel + PostgreSQL)

An end-to-end analysis of about 99,000 orders from **Olist**, a Brazilian e-commerce marketplace (2016–2018).
I cleaned the data in Excel, loaded 9 tables into PostgreSQL, answered 7 business questions with SQL,
checked the key results with basic statistics, and built an interactive one-page Excel dashboard.

![Olist dashboard](images/dashboard.png)

🎥 [Watch the 27-second demo](images/dashboard-demo.mov): the state and year slicers filtering the dashboard.

---

## The business problem
Olist connects small sellers to big Brazilian marketplaces. A manager wants to know:
- Is the business still growing?
- Which categories and sellers bring the money?
- Is delivery hurting customer satisfaction, and where?
- Do customers come back?

## Dataset
- **Source:** [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- **9 related tables:** orders (99,441), order_items (112,650), customers (99,441), sellers (3,095), products (32,951), payments (103,886), reviews (99,224), category translation (71, +2 missing categories added), geolocation (1,000,163 rows)
- Raw CSVs are not in this repo (size). Download them from the link above.

## Tools
| Tool | Used for |
|---|---|
| Excel (Online) | Profiling, cleaning, lookups, pivot tables, first statistics, dashboard |
| PostgreSQL | Tables, keys, imports, all business-question analysis |
| Statistics | Median vs mean, IQR outliers, skew, correlation |
| Git / GitHub | Version control and portfolio |

---

## Approach
1. **Business questions first.** I wrote 8 questions and defined the metrics before touching the data:
   - **GMV** = sum of item prices, excluding canceled and unavailable orders and freight
   - **AOV** = GMV ÷ distinct orders
   - **Late %** = orders delivered after the estimated date ÷ all delivered orders (dates only)
2. **Data quality checks in Excel.** I compared row counts with the source and profiled blanks per column. I found:
   - 1,027 seller zip codes had lost their leading zero
   - 610 products had no category, and 2 categories were missing from the translation file
   - 8 orders were marked "delivered" with no delivery date
3. **SQL in PostgreSQL.** I created 9 tables with primary and foreign keys and imported the CSVs, checking the row counts after every import. Then I answered the questions with JOINs, CASE WHEN, CTEs, subqueries and window functions (RANK, LAG, running totals).
4. **Join checks.** For each join I checked that no rows were lost or duplicated. For example:
   - An INNER JOIN to the category table silently dropped **R$178,572.55** of GMV (products with no category). Fixed with LEFT JOIN + COALESCE.
   - Joining items to payments would have added **R$617,471.64** of fake GMV (fan-out).
5. **Cross-checks.** I checked every key number a second way. For example, late % = 6.77% in SQL, 6.77% again in Excel from the state totals, and 6.8% in my earlier Excel cleaning.
6. **Interactive dashboard.** 5 KPI cards (GETPIVOTDATA), 3 pivot charts and 2 slicers (state, year), all built from one SQL table with one row per order. Each chart title states the finding. The state slicer leaves the state chart alone on purpose, so all 27 states stay comparable.

---

## Key findings
| # | Question | Finding |
|---|---|---|
| 1 | How is GMV changing? | GMV grew about **7×** during 2017 (R$120k in Jan → R$1.0M in Nov, likely Black Friday), then **stayed flat in 2018**. From Apr to Aug 2018, orders fell 7% and AOV fell 8%. |
| 2 | Which categories bring the most GMV? | The **top 3 categories** (health_beauty, watches_gifts, bed_bath_table) bring **26%** of GMV. watches_gifts earns about R$214 per order vs R$110 for bed_bath_table. |
| 3 | How concentrated are sellers? | The **top 10% of sellers (305 of 3,053)** bring **67.4%** of GMV. |
| 4 | How many deliveries are late, and where? | **6.77%** of delivered orders are late. The North-East is worst (**AL 21.4%**, MA 17.4%, SE 15.2%) vs SP 4.5%. RJ has the most late orders (1,495). |
| 5 | Do late orders get worse reviews? | Yes. Late orders average **2.3 stars vs 4.3** on time, and 62% of late orders get 1–2 stars (vs 9%). Orders that were never delivered score even lower, at **1.8 stars**. The correlation is only r = −0.27, because ratings drop like a cliff once an order is late rather than along a straight line. |
| 6 | Do customers come back? | Only **3.0%** of customers (2,887 of 94,983) ordered more than once. 9 of the top 10 customers by GMV bought only once. |
| 8 | Do instalment buyers spend more? | Credit card payments in 6+ instalments average **R$304**, vs R$96 for single payments. Correlation, not cause: people may choose instalments *because* the item is expensive. |

(Q7, the order-journey funnel, was left out to keep the scope focused.)

## Recommendations
1. **Fix delivery in the North-East first, and in RJ for volume.** Review couriers and set more realistic delivery estimates there. Late orders lose about 2 stars.
2. **Build repeat buying.** 97% of customers buy once. Start with on-time delivery (strongly linked to bad reviews in this data), then try post-purchase offers.
3. **Protect key sellers.** Two-thirds of GMV depends on 10% of sellers, so a dedicated account-management programme reduces the risk.
4. **Investigate the 2018 slowdown.** Both orders and AOV fell, so check marketing spend, competition and category mix.
5. **Promote high-value categories and instalment offers** on expensive items, and A/B test before scaling.

## Limitations
- No cost or commission data, so this measures GMV, not profit.
- No browsing or cart data, so no cart-abandonment analysis.
- 2016 and Sep–Oct 2018 are partial months and are left out of the trends.
- Orders still in transit are excluded from late %, so late % may be slightly understated.

---

## Repository structure
```
├── excel/        Excel workbooks (cleaning, lookups, pivots, statistics)
├── sql/          01–12: create tables, fixes and keys, analysis by topic, dashboard data
├── notes/        key-numbers.md: every important number and how it was checked
└── images/       dashboard screenshot and demo video
```

## How to reproduce
1. Download the CSVs from Kaggle.
2. Run `sql/01_create_tables.sql` and `sql/02_fixes_and_keys.sql` in PostgreSQL (update the CSV paths).
3. Run the analysis files `sql/03` → `sql/12` in order. `12_dashboard_data.sql` produces the table behind the dashboard.

---

**Author:** Hari Chandana Kusuma · MBA (Business Analytics) · [LinkedIn](https://www.linkedin.com/in/hari-chandana-kusuma)
