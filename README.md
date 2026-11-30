# E-commerce Analytics: Customer Segmentation and Cohort Performance

An end-to-end analysis of the Brazilian Olist e-commerce marketplace using MySQL, Python, and Power BI. The project explores sales, customer behavior, retention, product and seller performance, payments, reviews, and delivery operations.

## Project Overview

The analysis connects customer, order, item, payment, product, seller, review, and geolocation data to answer questions such as:

- How concentrated are customer purchases and revenue?
- Which customer groups are active, high value, or at risk?
- How often do customers purchase again after their first order?
- Which products, categories, and states contribute the most revenue?
- How do delivery timelines relate to on-time performance and reviews?
- Which payment methods and installment counts are most common?
- What product-category pairs may present cross-sell opportunities?

Revenue and customer value are calculated primarily from `order_items.price`. Freight is analyzed separately. Customer value in this project is historical observed revenue, not a predictive lifetime-value model.

## Power BI Dashboard

Open [`dashboard/Ecommerce_Analytics_Report.pbix`](./dashboard/Ecommerce_Analytics_Report.pbix) in Power BI Desktop. The report contains six pages:

| Page | Analysis |
|---|---|
| Overview | Revenue, order volume, average order value, revenue trend and forecast, payment mix, and installment spend |
| Customer RFM & CLV | RFM-based customer segments, historical customer value, and revenue concentration |
| Cohort Retention | Acquisition cohorts and repeat purchasing by months since first purchase |
| Geographic & Logistics SLA | State revenue and freight burden, delivery speed, on-time delivery, and fulfillment stages |
| Customer Experience & Reviews | Review scores, one-star rates, delivery-delay patterns, and lower-rated categories |
| Seller & Catalog Health | Seller dispatch, category freight burden, and category cross-sell rules |

The published report is available at [Power BI](https://app.powerbi.com/groups/me/reports/caf13aad-fb2d-423e-a1e9-7f220924c766/88826355fb5b5b1e8cfc?experience=power-bi). The link is also stored in [`dashboard/Dashboard Link.txt`](./dashboard/Dashboard%20Link.txt).

### Dashboard Screenshots

#### Overview

<p align="center">
  <img src="./screenshots/Overview.png" alt="Power BI overview page" width="900">
</p>

#### Customer RFM & CLV

<p align="center">
  <img src="./screenshots/Customer%20RFM%20&%20CLV.png" alt="Customer RFM and historical value dashboard" width="900">
</p>

#### Cohort Retention

<p align="center">
  <img src="./screenshots/Cohort%20Retention.png" alt="Cohort retention dashboard" width="900">
</p>

#### Geographic & Logistics SLA

<p align="center">
  <img src="./screenshots/Geographic%20&%20Logistics%20SLA.png" alt="Geographic and logistics dashboard" width="900">
</p>

#### Customer Experience & Reviews

<p align="center">
  <img src="./screenshots/Customer%20Experience%20&%20Reviews.png" alt="Customer experience and reviews dashboard" width="900">
</p>

#### Seller & Catalog Health

<p align="center">
  <img src="./screenshots/Seller%20&%20Catalog%20Health.png" alt="Seller and catalog health dashboard" width="900">
</p>

## Key Dashboard Results

The following values are displayed in the current Power BI report:

- **Revenue:** $13.59M across **99.44K orders**, with an average order value of **$136.68**.
- **Customer purchasing:** **96.89%** one-time buyers; average Month-1 cohort retention is **0.48%** and Month-3 retention is **0.25%**.
- **Revenue concentration:** the top 20% of customers contribute **56.78%** of observed customer revenue.
- **Geographic and delivery:** average delivery time is **12.50 days**, on-time delivery is **91.89%**, and freight burden is **14.21%**.
- **Customer experience:** average review score is **4.16**; **11.51%** of reviews are one star.
- **Seller operations:** average seller dispatch time is **2.80 days**.

These are report-specific figures. The notes and SQL analyses also contain results calculated from different customer populations, filters, and definitions. For example, one SQL result reports a **3.12%** repeat-customer rate, while the dashboard's one-time-buyer KPI implies a different repeat rate. Treat these as separate until the underlying populations and measures are reconciled; do not combine them into one headline metric.

## Data

The `datasets/` folder contains the Olist source tables and prepared analysis files.

| File | Contents |
|---|---|
| `olist_customers_dataset.csv` | Customer IDs, city, state, and postal-code prefix |
| `olist_orders_dataset.csv` | Order status and purchase, approval, shipping, and delivery timestamps |
| `olist_order_items_dataset.csv` | Products, sellers, item prices, and freight values per order |
| `olist_order_payments_dataset.csv` | Payment types, values, and installment counts |
| `olist_order_reviews_dataset.csv` | Review scores and comments |
| `olist_products_dataset.csv` | Product categories and physical attributes |
| `olist_sellers_dataset.csv` | Seller location attributes |
| `olist_geolocation_dataset.csv` | Postal-code geolocation information |
| `product_category_name_translation.csv` | Portuguese-to-English product category names |

Prepared files in the same folder include customer segments, RFM scores, product analysis, state names, and monthly time-series results. Additional notebook and SQL outputs are stored in their respective folders.

## Analysis Workflow

### 1. MySQL schema and data loading

[`sql/Phases/`](./sql/Phases/) contains standalone SQL scripts for Phases 3–13. The Phase 1 database setup is [`sql/Baisc_Analysis/01_database_setup.sql`](./sql/Baisc_Analysis/01_database_setup.sql); the other foundational scripts are in [`sql/Baisc_Analysis/`](./sql/Baisc_Analysis/). The original combined script is retained in [`sql/Raw/e-commerce_analysis.sql`](./sql/Raw/e-commerce_analysis.sql), and exported query results are in [`sql/reports/`](./sql/reports/).

Run the Phase 1 setup script first. It creates the MySQL schema, defines monetary data types and primary keys, and loads the source CSVs with `LOAD DATA LOCAL INFILE`. Use a MySQL connection that permits `LOCAL INFILE`; the example paths are relative to the project directory and may need adjustment for your environment. The Olist source does not contain a customer signup timestamp or a carrier identifier: cohort analysis therefore uses first purchase, and delivery SLA results are reported at order/state level.

### 2. Python analysis

[`notebook/Ecommerce_Analysis.ipynb`](./notebook/Ecommerce_Analysis.ipynb) contains exploratory analysis and visualizations. Generated files include [`apriori_rules.csv`](./notebook/apriori_rules.csv), cohort summaries and heatmap data, [`cohorts_retention_cleaned.csv`](./notebook/cohorts_retention_cleaned.csv), and [`forecast_series.csv`](./notebook/forecast_series.csv). The cohort visualizations are [`cohort_retention_heatmap.png`](./notebook/cohort_retention_heatmap.png) and [`retention_trend_plot.png`](./notebook/retention_trend_plot.png).

### 3. Power BI reporting

The Power BI report presents the SQL and Python analyses as an interactive, multi-page dashboard. Supporting screenshots are in `screenshots/`.

## Phase-to-Artifact Map

| Phase | Focus | Main artifacts |
|---|---|---|
| 1 | Schema architecture and ingestion | [`01_database_setup.sql`](./sql/Baisc_Analysis/01_database_setup.sql) |
| 2 | Data quality and cleansing | [`Ecommerce_Analysis.ipynb`](./notebook/Ecommerce_Analysis.ipynb), [`data_quality_audit.csv`](./sql/reports/data_quality_audit.csv), [`orphan_id_checks.csv`](./sql/reports/orphan_id_checks.csv), [`iqr_outlier_summary.csv`](./sql/reports/iqr_outlier_summary.csv) |
| 3 | Sales and time-series growth | [`03_sales_performance_timeseries.sql`](./sql/Phases/03_sales_performance_timeseries.sql), [`time_series_analysis.csv`](./sql/reports/time_series_analysis.csv), Power BI Overview |
| 4 | Customer RFM and segmentation | [`04_customer_rfm_segmentation.sql`](./sql/Phases/04_customer_rfm_segmentation.sql), [`rfm_scores.csv`](./sql/reports/rfm_scores.csv), Power BI Customer RFM & CLV |
| 5 | Historical CLV and Pareto | [`05_customer_lifetime_value_pareto.sql`](./sql/Phases/05_customer_lifetime_value_pareto.sql), [`customer_clv.csv`](./sql/reports/customer_clv.csv), [`clv_pareto.csv`](./sql/reports/clv_pareto.csv) |
| 6 | Monthly cohort retention | [`06_monthly_cohort_retention.sql`](./sql/Phases/06_monthly_cohort_retention.sql), [`cohorts_retention_cleaned.csv`](./notebook/cohorts_retention_cleaned.csv), retention heatmap, Power BI Cohort Retention |
| 7 | Geographic and regional analysis | [`07_geographic_regional_analysis.sql`](./sql/Phases/07_geographic_regional_analysis.sql), [`state_sales.csv`](./sql/reports/state_sales.csv), Power BI Geographic & Logistics SLA |
| 8 | Delivery SLA and logistics | [`08_delivery_sla_logistics.sql`](./sql/Phases/08_delivery_sla_logistics.sql), [`delivery_sla_performance.csv`](./sql/reports/delivery_sla_performance.csv), Power BI Geographic & Logistics SLA |
| 9 | Payment methods and installments | [`09_payment_method_installment_analytics.sql`](./sql/Phases/09_payment_method_installment_analytics.sql), [`payment_performance.csv`](./sql/reports/payment_performance.csv), [`installment_depth_vs_avg.csv`](./sql/reports/installment_depth_vs_avg.csv), Power BI Overview |
| 10 | Reviews and delivery impact | [`10_review_score_delivery_impact.sql`](./sql/Phases/10_review_score_delivery_impact.sql), Power BI Customer Experience & Reviews |
| 11 | Seller performance | [`11_seller_performance_ranking.sql`](./sql/Phases/11_seller_performance_ranking.sql), Power BI Seller & Catalog Health |
| 12 | Order lifecycle and operational status | [`12_order_lifecycle_operational_status.sql`](./sql/Phases/12_order_lifecycle_operational_status.sql), Power BI Geographic & Logistics SLA |
| 13 | Catalog and inventory dimensions | [`13_catalog_inventory_dimensions.sql`](./sql/Phases/13_catalog_inventory_dimensions.sql), [`product_analysis.csv`](./sql/reports/product_analysis.csv), Power BI Seller & Catalog Health |
| 14 | Market-basket analysis | [`apriori_rules.csv`](./notebook/apriori_rules.csv), [`rules_display.csv`](./sql/reports/rules_display.csv), Power BI Seller & Catalog Health |
| 15 | Demand and revenue forecasting | [`forecast_series.csv`](./notebook/forecast_series.csv), [`revenue_forecast.csv`](./sql/reports/revenue_forecast.csv), [`revenue_forecast_metrics.csv`](./sql/reports/revenue_forecast_metrics.csv), Power BI Overview |

## Analytical Methods

- **Data quality:** completeness, duplicate and orphan checks, timestamp review, and outlier exploration.
- **RFM segmentation:** recency, order frequency, and monetary value. Since approximately 97% of customers make one purchase, frequency has limited ability to distinguish most customers; the business segments therefore emphasize recency and monetary value.
- **Historical customer value and Pareto analysis:** observed item revenue aggregated by customer and ranked to assess revenue concentration.
- **Cohort retention:** Olist does not provide a signup timestamp, so customers are grouped by first-purchase month and measured for activity in later calendar months. A zero in a particular cohort month means no purchase was observed in that month, not that the customer never returned at another time.
- **Sales, product, and state analysis:** revenue, order counts, average values, category contribution, and regional comparisons.
- **Logistics and customer experience:** delivery duration, estimated-versus-actual delivery, freight, review scores, and seller dispatch time.
- **Payments and basket analysis:** payment method mix, installment behavior, and category-level co-purchase rules.
- **Time series:** monthly order and revenue trends, with a forecast series for the dashboard.

## Findings and Business Opportunities

- **Retention is the primary opportunity.** About 96.9% of customers are one-time buyers in the current dashboard calculation. The high one-time share means customer acquisition is not translating into frequent repeat purchasing.
- **Customer monetary value is highly skewed.** The notes report observed customer revenue from approximately $1 to $13,440. A small number of high-value customers contribute disproportionately to revenue.
- **Revenue scale and value per customer differ by state.** São Paulo leads on total revenue, while smaller states such as Paraíba can show higher average customer value. Revenue and average value should be considered together.
- **Revenue peaks in November 2017.** Interpret partial months at the beginning and end of the observation period cautiously.
- **Delivery delays warrant attention.** The dashboard shows lower review scores among later-delivered orders, with a higher one-star rate for orders delayed by four or more days.
- **Category and seller comparisons can guide action.** Use freight burden, review performance, sales contribution, and basket associations together; validate transaction counts before operationalizing cross-sell recommendations or small-category value estimates.

## Recommended Actions

1. Test retention and second-purchase campaigns for recent customers.
2. Prioritize re-engagement for high-value customers who have become inactive.
3. Use São Paulo for scale-focused activity while assessing customer value in smaller states separately.
4. Review delivery delays and fulfillment stages to identify where on-time performance can improve.
5. Use category sales, freight, review, and cross-sell evidence to inform inventory and marketing decisions.
6. Reconcile metric definitions and customer populations before presenting a single repeat-rate or retention KPI externally.

## Repository Structure

```text
.
├── dashboard/                 # Power BI report and icons
├── datasets/                  # Olist source data and prepared CSVs
├── notebook/                  # Python analysis and generated outputs
├── screenshots/               # Power BI dashboard pages
├── sql/
│   ├── Baisc_Analysis/        # Foundational numbered SQL scripts
│   ├── Phases/                # Phase 3-13 SQL scripts
│   ├── Raw/                   # Original combined SQL script
│   └── reports/               # Exported SQL analysis results
├── notes.txt                  # Analysis notes, results, and caveats
└── scope.txt                  # Original project scope and phases
```

## Tools

- **MySQL:** relational schema, CSV ingestion, joins, CTEs, window functions, and aggregations
- **Python:** pandas, NumPy, Matplotlib, and Seaborn analysis and visualization
- **Power BI:** Power Query, DAX, and interactive reporting

