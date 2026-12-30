# SQL Server Data Warehouse — Medallion Architecture & BI Analytics

![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL%20%26%20SSMS-CC2927?logo=microsoftsqlserver&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Star%20Schema%20%26%20DAX-F2C811?logo=powerbi&logoColor=black)
![Architecture](https://img.shields.io/badge/Architecture-Medallion%20(Bronze%20%7C%20Silver%20%7C%20Gold)-0078D4)

- **SQL Scripts:** [sql/](sql/) (`01_bronze/`, `02_silver/`, `03_gold/`)
- **Power BI Dashboard:** [powerbi/Data WareHouse.pbix](powerbi/Data%20WareHouse.pbix)

---

## 📖 Project Overview

In this project, you:

1. **Design the architecture:** a modern data warehouse with three layers, **Bronze**, **Silver**, and **Gold**.
2. **Build the ETL pipelines:** load the source files (`CRM`, `ERP`, and `JSON`) and move the data through the layers.
3. **Model the data:** facts and dimensions (`Star Schema`), ready for reports.
4. **Analyze it:** answer business questions with SQL and Power BI.

---

## 🛠️ Important Links & Tools

- **SQL Server & SSMS:** T-SQL DDL and stored procedures (`ddl_bronze.sql`, `proc_load_bronze.sql`, `ddl_silver.sql`, `proc_load_silver.sql`, `ddl_gold.sql`, `proc_load_gold.sql`).
- **Power BI Desktop:** star-schema modeling, DAX measures, and executive reporting (`powerbi/Data WareHouse.pbix`).
- **draw.io:** architecture and integration diagrams exported to `docs/`.
- **Git & GitHub:** repository version control and portfolio documentation.

---

## Building the Data Warehouse (Data Engineering)

### Objective
Develop a modern data warehouse using SQL Server to consolidate sales, customer, product, and web event data—enabling analytical reporting and informed decision-making.

### Specifications
- **Data Sources:** Import data from **CRM** (`crm_customers.csv`), **ERP** (`erp_products.csv`, `erp_sales_historical.csv`, `erp_sales_incremental_2026.csv`, `erp_sales_incremental_2026_2.csv`), and nested **JSON** web events (`web_events.json`).
- **Data Quality:** Cleanse dates, currencies, genders, ratings, and invalid keys/quantities; deduplicate records and combine historical + 2026 incremental sales in Silver.
- **Integration:** Unify sources into `silver.erp_total_sales` and star-schema tables (`gold.dim_customers`, `gold.dim_products`, `gold.fact_sales`, `gold.fact_events`).
- **Scope:** Full-load `TRUNCATE & INSERT` orchestration across Bronze, Silver, and Gold with `TRY...CATCH` error handling.
- **Documentation:** Clear architecture, integration, and data-model visuals stored in `docs/`.

### High-Level Architecture & Integration

![High Level Project Architecture](docs/High%20Level%20Project%20Architecture.drawio.png)

![Integration Model](docs/Intgeration%20Model.drawio.png)

### Data Model (Star Schema)

![Data Model](docs/Data%20Model.png)

---

## BI: Analytics & Reporting (Data Analysis)

### Objective
Develop SQL- and Power BI-based analytics to deliver detailed insights into:

- **Customer Behavior**
- **Product Performance**
- **Sales Trends**

These insights empower stakeholders with key business metrics, enabling strategic decision-making.

### Executive Summary Preview

![Executive Summary](docs/Executive%20Summary.png)

| Business Question | Answer / Key Takeaway | Supporting Artifact |
| :--- | :--- | :--- |
| **What is the overall sales performance in Q1 2026 vs. prior year?** | Net sales fell **11.1% YoY to $4.12M** (Gross profit: **$754K**, down 10.8%; Orders: **4,732**, down 10.2%; Active customers: **3,061**, down 6.4%; Avg order value: **$872**, down 0.9%), while **Gross margin held at 18.3%** (+0.1 pts). | `gold.fact_sales` & `Executive Summary.png` |
| **Which categories drove the revenue decline?** | **Sports** ($1,089K, **-13%**), **Home & Kitchen** ($1,024K, **-12%**), **Electronics** ($997K, **-10%**), and **Fashion** ($1,014K, **-8%**). | `gold.dim_products` & `gold.fact_sales` |
| **How do discounts impact gross margin?** | Margin drops as discounts deepen: **0% off (26.5%)**, **5% off (22.8%)**, **10% off (18.5%)**, **15% off (13.3%)**, and **20% off (7.9%)**. | `gold.fact_sales` & `Executive Summary.png` |
| **Where are sales concentrated by city?** | **Cairo (37%)**, **Giza (23%)**, **Alexandria (20%)**, **Tanta (10%)**, and **Mansoura (10%)**. | `gold.dim_customers` & `Executive Summary.png` |
| **What data-quality gaps should be fixed upstream?** | **Segment is `n/a` for 24% of sales**, city casing needs standardization at source, and average app rating is **3.6 / 5**. | `gold.fact_events` & `silver.load_silver` |

---

## Project Workflow (End-to-End Pipeline)

```text
[1. Sources]      data/raw/ (CRM CSVs, ERP CSVs, web_events.json)
       │
       ▼
[2. Bronze Layer] sql/01_bronze/ (ddl_bronze.sql, proc_load_bronze.sql)
       │
       ▼
[3. Silver Layer] sql/02_silver/ (ddl_silver.sql, proc_load_silver.sql)
       │
       ▼
[4. Gold Layer]   sql/03_gold/ (ddl_gold.sql, proc_load_gold.sql)
       │
       ▼
[5. Power BI]     powerbi/Data WareHouse.pbix & docs/
