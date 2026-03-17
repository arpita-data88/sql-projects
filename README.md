# 🛒 E-Commerce User Events — Funnel Analysis

> **SQL-based analysis of e-commerce user behavior** — from page view to purchase —  
> uncovering conversion bottlenecks, revenue drivers, and customer patterns.

---

## 📌 Project Overview

This project analyzes event-level data from an e-commerce platform to understand  
how users move through the purchase funnel. Using **11 structured SQL queries**,  
it tracks user behavior across 5 funnel stages, measures conversion and drop-off  
at each step, and surfaces actionable insights on traffic quality, revenue, and  
customer segmentation.

The analysis is built entirely in **SQL Server (T-SQL)** and visualized in **Tableau**.

---

## 🎯 Business Questions Answered

| # | Business Question |
|---|-------------------|
| 1 | How many users visit, add to cart, and actually purchase? |
| 2 | What is the conversion rate at each funnel stage? |
| 3 | Where do users drop off the most in the funnel? |
| 4 | Which traffic sources bring the highest-converting users? |
| 5 | How long does it take users to go from view → cart → purchase? |
| 6 | What share of customers are one-time vs repeat buyers? |
| 7 | What is the average order value and revenue per visitor? |
| 8 | Which products have the worst view-to-purchase conversion? |
| 9 | How does daily conversion rate trend over time? |

---

## 📂 File Structure

```
sql-projects/
│
├── README.md
└── ecommerce_funnel_analysis.sql     ← All 11 queries with comments
```

---

## 🔍 Query Index

| Query | Topic | Description |
|-------|-------|-------------|
| Q01 | Data Exploration | Row count, distinct event types, unique users |
| Q02 | Event Distribution | Activity volume and unique users per event type |
| Q03 | Funnel Analysis | Stage-wise user counts + step-by-step conversion rates |
| Q04 | Traffic Source Performance | Views, cart adds, purchases broken down by source |
| Q05 | User Journey Timing | Avg minutes from view → cart → purchase |
| Q06 | Customer Segmentation | One-time buyers vs repeat customers |
| Q07 | Revenue Funnel | AOV, revenue per buyer, revenue per visitor |
| Q08 | Worst Converting Products | Top 10 products by lowest conversion rate |
| Q09 | Purchase Distribution | Frequency of purchases per user |
| Q10 | Funnel Drop-off Analysis | Users lost at each stage (all-time) |
| Q11 | Daily Conversion Trend | Day-by-day funnel performance over time |

---

## 🛠️ Tools & Technologies

| Tool | Usage |
|------|-------|
| SQL Server (T-SQL) | All querying and analysis |
| SSMS | Query development and testing |
| Tableau Public | Dashboard and visualization |
| GitHub | Version control and portfolio |

---

## 💡 Key SQL Techniques Used

- **CTEs (`WITH` clause)** — clean, readable multi-step logic across complex queries
- **Conditional Aggregation** — `CASE WHEN` inside `COUNT()` and `SUM()` for pivot-style funnel tables
- **`NULLIF()` for safe division** — prevents divide-by-zero errors in all conversion rate calculations
- **`TRY_CONVERT()`** — fault-tolerant date casting that handles messy/null date data gracefully
- **`DATEDIFF` + `CAST AS FLOAT`** — precise time-gap calculations for user journey analysis
- **Rolling 30-day window** — dynamic date filter using `MAX(event_date) - 30 days`
- **`TOP N` with `ORDER BY`** — identifying worst-performing products efficiently
- **`HAVING` clause** — filtering aggregated results (e.g. products with at least 1 view)

---

## 📊 Tableau Dashboard

The funnel analysis is also visualized as an interactive dashboard on Tableau Public.

> 🔗 **[View the E-Commerce Funnel Analysis Dashboard →](https://public.tableau.com/app/profile/arpita.subhalaxmi/vizzes)**

---

## 👩‍💻 About

**Arpita**  
BTech Mechanical | MBA Finance & IT | Executive PG in Data Science & AI (Intellipaat)- Ongoing  
Skills: SQL · Python · Tableau · Power BI · Statistics  
📍 Bangalore, India

🔗 [LinkedIn]((https://www.linkedin.com/in/arpita-smruti-subhalaxmi-a77b88s55/))  
📊 [Tableau Public](https://public.tableau.com/app/profile/arpita.subhalaxmi/vizzes)

---

*This project is part of my data analytics portfolio. All queries are original work.*

