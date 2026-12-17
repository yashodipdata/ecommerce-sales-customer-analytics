# E-Commerce Sales & Customer Analytics

An end-to-end data analytics project analyzing **10,000 e-commerce orders** to understand sales performance, profitability, customer behavior, product performance, regional trends, and payment preferences. The project uses **SQL (MySQL), Excel, Power BI (DAX), and Python**.

## 📊 Power BI Dashboard

The interactive Power BI dashboard brings the project's key performance indicators and business analysis together.

![Power BI Dashboard](PowerBi_Dashboard.png.png)

**Dashboard features**
- KPI cards: Total Sales, Total Profit, Total Orders, Total Customers, Average Order Value, and Profit Margin.
- Sales trends by month, region, product, and category.
- Customer and payment-mode analysis.
- Loss-making order analysis by product, region, and discount.
- Interactive Year, Region, and Category slicers.

[Open the Power BI file (.pbix)](Ecommerce_Sales_Customer_Analytics.pbix)

## 📌 Project Overview

The objective is to turn transaction-level e-commerce data into actionable business insights using SQL, Excel, Power BI, and Python.

## 🎯 Business Objectives

- Analyze overall sales and profit performance.
- Identify top- and low-performing products.
- Analyze category and regional performance.
- Identify high-value customers.
- Analyze monthly sales trends and payment preferences.
- Identify loss-making orders and assess discount impact.
- Present actionable business recommendations.

## 🛠️ Tools & Technologies

- **MySQL** — data validation, SQL analysis, aggregations, subqueries, CTEs, and window functions.
- **Microsoft Excel** — data inspection, cleaning, and analysis.
- **Power BI** — interactive dashboard and data visualization.
- **DAX** — KPI and business performance measures.
- **Python** — exploratory data analysis using Pandas, NumPy, and Matplotlib.
- **Google Colab** — notebook environment.
- **GitHub** — project version control and documentation.

## 📁 Project Files

- [sql_sales.sql](sql_sales.sql) — SQL table setup, data checks, deduplication, and analysis queries.
- [Ecommerce_Sales_Customer_Analytics_Python.ipynb](Ecommerce_Sales_Customer_Analytics_Python.ipynb) — Python exploratory data analysis notebook.
- [Ecommerce_Sales_Customer_Analytics.pbix](Ecommerce_Sales_Customer_Analytics.pbix) — Power BI report file; download and open with Power BI Desktop.
- [PowerBi_Dashboard.png.png](PowerBi_Dashboard.png.png) — dashboard preview image.
- [README.md](README.md) — project documentation.

## 🧹 Data Cleaning & Reproducibility

The SQL script includes data-quality checks and a `SELECT DISTINCT` step to create a deduplicated analysis table. The Python notebook currently loads `ecommerce_sales_cleaned2.csv` directly and therefore starts from a pre-cleaned dataset; the raw-to-clean transformation is not fully reproducible from the files currently in this repository.

The notebook's saved dataset summary shows 10,000 rows and 14 columns. It also reports seven distinct payment-mode labels, including a lowercase `upi`. The dashboard currently displays five payment modes, so the category mapping should be reconciled before treating the dashboard and notebook as fully consistent.

**Missing values:** The available notebook summary reports no null values in `Discount`. This README does not claim that missing discount values were filled. The repository does not currently include the CSV used by the notebook.

## 🗂️ Data Source

The notebook references `ecommerce_sales_cleaned2.csv`, but that file is not currently included in the repository. The dataset's origin (synthetic, public, or privately provided) is not documented in the project files. Add the CSV or document its verified source before describing the project as fully reproducible.

## 📊 Dataset Snapshot

- **Records:** 10,000 orders.
- **Columns:** 14.
- **Date coverage:** 2025–2026 (exact minimum and maximum dates should be confirmed from the source CSV before publishing a more precise range).

## 📈 Key KPIs

| KPI | Value |
|---|---:|
| Total Sales | ₹18,34,56,180 |
| Total Profit | ₹1,56,04,873.69 |
| Total Orders | 10,000 |
| Total Customers | 2,450 |
| Average Order Value | ₹18,345.62 |
| Profit Margin | 8.51% |

## 🔍 Key Insights

- Laptop generated the highest sales.
- Electronics was the highest-performing category by sales and profit.
- West was the best-performing region in terms of sales and profit.
- Shoes had the highest profit margin at 25.84%.
- February 2026 had the lowest monthly sales.
- Smartphones had the highest number of loss-making orders at the 25% discount level.
- Laptops generated high sales but had a relatively low profit margin of 5.97%.

## 💡 Business Recommendations

- **Improve Laptop profitability:** Laptop profit margin is **5.97%**, below the overall project margin of **8.51%**. Review supplier costs, pricing, and discount levels to identify opportunities to improve the margin.
- **Review Smartphone promotions:** Investigate orders with a 25% discount because smartphones show the highest number of loss-making orders.
- **Build on the West region's performance:** Analyze the drivers of its higher sales and profit, then test whether those practices can be applied in other regions.
- **Protect high-margin products:** Evaluate inventory and promotion opportunities for Shoes, which has the highest reported product margin at **25.84%**.
- **Investigate the February 2026 dip:** Compare product mix, region, order volume, and discount activity to identify the reasons for the lowest monthly sales.

## 🔎 Analysis Areas

1. Data understanding and quality checks
2. Data preparation and deduplication
3. KPI analysis
4. Product and category analysis
5. Regional analysis
6. Monthly sales analysis
7. Customer analysis
8. Payment-mode analysis
9. Loss and discount analysis
10. Business insights and recommendations

## 👤 Author

**Yashodip Patil**  
 aspiring Data Analyst | BCA Graduate

Skills: SQL | Excel | Power BI | Python
