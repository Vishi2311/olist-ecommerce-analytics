# Olist E-Commerce Data Analytics

## Project Overview

An end-to-end e-commerce analytics project using PostgreSQL and Power BI to analyze sales, customers, products, payments, delivery performance, and customer reviews.

The project uses the Brazilian Olist e-commerce dataset and demonstrates the workflow from relational data analysis to interactive business intelligence dashboards.

## Tools Used

- PostgreSQL
- SQL
- Power BI
- DAX
- Data Modeling
- Data Visualization

## Dataset

The database uses the following tables under the `olist` schema:

- `customers`
- `geolocation`
- `order_items`
- `order_payments`
- `order_reviews`
- `orders`
- `product_category_translation`
- `products`
- `sellers`

## Power BI Dashboards

### Dashboard 1 — Executive Overview

Focuses on high-level business performance:

- Total Revenue
- Total Orders
- Total Customers
- Average Order Value
- Revenue trends
- Customer type
- On-time delivery
- Review performance
- Seller performance
- Delivery metrics

### Dashboard 2 — Customer & Product Analysis

Focuses on customer behavior and product performance:

- Repeat Customer %
- Customer segmentation
- Product category performance
- Products sold
- Top customers
- Customer orders vs revenue
- Category analysis

### Dashboard 3 — Operations & Payment Analysis

Focuses on operational and payment performance:

- Total Payment Value
- Payment Value by Payment Type
- Orders by Payment Method
- Delivery Performance
- Late Orders
- Average Delivery Variance
- Monthly Order Trend
- Monthly Payment Value Trend
- Orders by Review Score

## Key Results

| Metric | Result |
|---|---:|
| Total Revenue | ₹13,591,643.70 |
| Total Orders | 99,441 |
| Total Customers | 96,096 |
| Repeat Customers | 2,997 |
| Repeat Customer % | 3.12% |
| Total Payment Value | ₹16,008,872.12 |
| On-Time Delivery | 91.89% |
| Average Delivery Variance | -11.88 days |
| Average Review Score | 4.09 / 5 |

## Key Business Insights

- Health & Beauty generated the highest category revenue at approximately ₹1.26M.
- Bed Bath & Table had the highest number of items sold among the top categories, with 11,115 items.
- Credit cards were the dominant payment method, with 76,795 transactions and approximately ₹12.54M in payment value.
- 91.89% of delivered orders arrived on or before the estimated delivery date.
- The average delivery variance was -11.88 days, meaning orders were delivered earlier than estimated on average.
- The average review score was 4.09/5, indicating generally positive customer satisfaction.
- November 2017 was one of the strongest months, with approximately ₹1.01M in product revenue and 7,544 orders.

## SQL Analysis

The `sql/olist_analysis.sql` file contains the main queries used for:

1. Core business KPIs
2. Product and category analysis
3. Seller performance
4. Payment analysis
5. Delivery analysis
6. Review analysis
7. Monthly trends
8. Power BI validation

## Project Structure

```text
olist-ecommerce-analytics/
├── sql/
│   └── Olist_Day1_SQL.sql 
        Olist_Day2_SQL.sql 
        Olist_Day4_SQL.sql 
        Olist_Day5_SQL.sql
├── powerbi/
│   └── Olist_Ecommerce_Analytics.pbix
├── screenshots/
│   ├── dashboard_1.png
│   ├── dashboard_2.png
│   └── dashboard_3.png
└── README.md
```

## Resume Project Title

**Olist E-Commerce Data Analytics — SQL & Power BI**

## Resume Summary

Analyzed ~100K e-commerce orders and 96K+ customers using PostgreSQL and Power BI; built a 3-page interactive dashboard covering executive KPIs, customer/product analysis, and operations/payment performance. Developed DAX measures and validated key business metrics against SQL results, including ₹13.59M revenue, ₹16.01M payment value, 3.12% repeat customers, and 91.89% on-time delivery.

## Future Improvements

- Add automated data refresh
- Add customer lifetime value analysis
- Add cohort and retention analysis
- Add seller delivery-performance analysis
- Add profitability/margin analysis if cost data becomes available
