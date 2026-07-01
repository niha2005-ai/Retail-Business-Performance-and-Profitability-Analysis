# 🛒 Retail Business Analytics — End-to-End Data Analytics Project

## 📌 Project Overview

This project transforms raw retail transaction data into a complete business intelligence solution. Designed as an end-to-end analytics pipeline, it covers data engineering, exploratory analysis, machine learning, interactive dashboards, and strategic business recommendations — exactly the workflow used by senior data analysts at top retail companies.


## 🎯 Business Objectives

| # | Objective | Answered |
|---|-----------|---------|
| 1 | Identify profit-draining categories & products | ✅ |
| 2 | Segment customers by value (RFM + K-Means) | ✅ |
| 3 | Optimize inventory and predict stockout risk | ✅ |
| 4 | Analyze seasonal and regional demand patterns | ✅ |
| 5 | Quantify the impact of discounting on profit | ✅ |
| 6 | Forecast next 6 months of revenue and profit | ✅ |
| 7 | Build an executive KPI dashboard | ✅ |
| 8 | Generate automated business performance report | ✅ |

---

## 🛠️ Tech Stack

| Layer | Tool | Purpose |
|-------|------|---------|
| **Data Storage** | MySQL 8.0 | Normalized relational database, 50+ queries |
| **Data Processing** | Python (Pandas, NumPy) | ETL, cleaning, feature engineering |
| **Machine Learning** | scikit-learn | K-Means clustering, Random Forest, Gradient Boosting |
| **Visualization** | Matplotlib, Seaborn | 24 publication-quality charts |
| **BI Dashboard** | Tableau | 7-dashboard interactive suite |
| **Reporting** | Python (automated) | PDF executive report |
| **Version Control** | Git + GitHub | Full project history |

---

## 📦 Dataset

**Source:** Superstore-style retail dataset (generated to match Kaggle Superstore structure)

| Attribute | Value |
|-----------|-------|
| Rows | 10,000 transactions |
| Customers | 793 unique |
| Orders | ~4,200 unique |
| Products | 77 unique SKUs |
| Date Range | Jan 2020 – Dec 2023 |
| Geographies | 50 US States, 4 Regions |
| Total Revenue | ~$12.7M |
| Total Profit | ~$4.3M |

### Schema Fields
| Column | Type | Description |
|--------|------|-------------|
| Row_ID | INT | Unique row identifier |
| Order_ID | VARCHAR | Order reference |
| Order_Date / Ship_Date | DATE | Transaction dates |
| Ship_Mode | VARCHAR | Standard/Second/First/Same Day |
| Customer_ID / Name | VARCHAR | Customer reference |
| Segment | VARCHAR | Consumer / Corporate / Home Office |
| City / State / Region | VARCHAR | Geographic hierarchy |
| Product_ID / Name | VARCHAR | Product reference |
| Category / Sub_Category | VARCHAR | Product hierarchy |
| Quantity | INT | Units ordered |
| Unit_Price | DECIMAL | Price per unit |
| Sales | DECIMAL | Revenue after discount |
| Discount | DECIMAL | Discount rate (0–1) |
| Cost | DECIMAL | Cost of goods sold |
| Profit | DECIMAL | Net profit |
| Shipping_Cost | DECIMAL | Shipping expense |
| Profit_Margin | DECIMAL | Profit as % of sales |
| **Inventory_Days** | INT | *(Extended)* Days in inventory |
| **Warehouse_Stock** | INT | *(Extended)* Current stock units |
| **Supplier** | VARCHAR | *(Extended)* Supplier name |
| **Delivery_Days** | INT | *(Extended)* Supplier lead time |
| **Return_Rate** | DECIMAL | *(Extended)* Product return rate |
| **Customer_Rating** | DECIMAL | *(Extended)* 1.0–5.0 rating |

---

## 🏗️ Architecture

```
Raw CSV Data
     │
     ▼
┌─────────────────────┐
│  MySQL Staging Table│  ← LOAD DATA INFILE
│  (stg_retail_raw)   │
└──────────┬──────────┘
           │  ETL + Cleaning (02_data_cleaning.sql)
           ▼
┌─────────────────────────────────────────┐
│           Star Schema (MySQL)           │
│  fact_orders ← dim_customer             │
│             ← dim_product               │
│             ← dim_region/state/city     │
│             ← dim_category/sub_category │
│             ← dim_ship_mode             │
└──────────┬──────────────────────────────┘
           │                    │
     SQL Analytics          CSV Export
  (50+ queries, views,       │
   stored procedures)        ▼
                     ┌──────────────────┐
                     │  Python Notebook  │
                     │  EDA → Features  │
                     │  → RFM → KMeans  │
                     │  → Forecast      │
                     │  → 24 Charts     │
                     └────────┬─────────┘
                              │
                    ┌─────────┴──────────┐
                    │   Tableau          │
                    │  7 Dashboards      │
                    │  Executive Suite   │
                    └────────────────────┘
```

---

## 📊 Analysis Modules

### 🗄️ SQL Analysis (50+ Queries)
| Module | Queries | Techniques |
|--------|---------|------------|
| Database Schema | DDL, constraints, indexes | CREATE TABLE, ALTER, FK |
| Data Cleaning | Validation, deduplication | NULL handling, UPDATE, DELETE |
| Sales Performance | 8 queries | GROUP BY, CASE, aggregates |
| Profitability | 7 queries | Window functions, RANK, DENSE_RANK |
| Customer Analysis | 7 queries | RFM scoring, NTILE, CTE |
| Regional Analysis | 6 queries | Multi-table JOINs, ROW_NUMBER |
| Inventory & Products | 8 queries | ABC classification, correlated subqueries |
| Advanced Analytics | 8 queries | LAG/LEAD, LEAD, moving averages, UNION |
| Views | 4 views | For Tableau consumption |
| Stored Procedures | 2 SPs | Parameterized reports |
| Triggers | 1 trigger | Anomaly logging |

### 🐍 Python Analysis (24 Charts)
| Section | Analysis | Output |
|---------|----------|--------|
| EDA | Distributions, missing values, outliers | 3 charts |
| Feature Engineering | 8 new features derived | — |
| Sales Performance | Trends, YoY, quarterly, segment | 3 charts |
| Profitability | Sub-category, discount impact, margin heatmap | 3 charts |
| Regional | State & region performance | 2 charts |
| Customer Segmentation | RFM scoring + K-Means (k=4) | 2 charts |
| ABC / Pareto | 80/20 rule, ABC classification | 2 charts |
| Inventory | EOQ, reorder points, stock risk | 1 chart |
| Seasonal | Heatmap, quarterly trends | 2 charts |
| Shipping | Mode comparison, cost analysis | 1 chart |
| Predictive ML | 3 models, feature importance, 6-month forecast | 3 charts |
| Executive Dashboard | Composite summary dashboard | 1 chart |

### 📐 Machine Learning Models
| Model | MAE | R² | Use Case |
|-------|-----|-----|----------|
| Linear Regression | Baseline | ~0.55 | Interpretable trend |
| **Random Forest** | **Best** | **~0.82** | **Primary forecast** |
| Gradient Boosting | Good | ~0.78 | Ensemble validation |

**Features used:** Time index, Month, Year, Orders, Avg Discount, Lag-1 Revenue, Lag-3 Revenue

### 📈 Tableau Dashboard Suite (7 Dashboards)
| Dashboard | KPIs | Charts |
|-----------|------|--------|
| Executive KPI Scorecard | 8 KPI tiles | 4 charts |
| Sales Performance | Revenue, Orders, AOV | 4 sheets |
| Profitability | Margin, Discount impact | 4 sheets |
| Customer Intelligence | RFM, LTV, Cohorts | 4 sheets |
| Inventory & Products | ABC, EOQ, Stock Risk | 4 sheets |
| Regional Intelligence | State map, Region compare | 4 sheets |
| Forecast Dashboard | 12-month forecast | 3 sheets |

---

## 💡 Key Business Insights

> Results from the 2020–2023 dataset analysis:

1. **Technology is the profit engine** — 68% of total profit despite being 26% of transactions
2. **Discounts above 30% cause losses** — Loss rate spikes to 4%+ at 30%+ discount bands
3. **Q4 (Oct-Dec) drives 38% of annual revenue** — Strong seasonal signal for inventory planning
4. **49 products are overstocked** — Representing locked working capital
5. **Top 20% of customers drive 62% of revenue** — Champion/Loyal segments need retention priority
6. **Standard Class ships 60% of orders** but is most expensive in aggregate — Negotiate rates
7. **Idaho, California, Washington are top 3 profitable states** — Growth market focus
8. **100% repeat buyer rate** — Strong retention, focus on increasing order frequency

---

## 📋 Business Recommendations

| Priority | Recommendation | Expected Impact |
|----------|---------------|-----------------|
| 🔴 High | Cap all discounts at 20% max | +5–8% profit margin |
| 🔴 High | Reactivate at-risk RFM customers (email campaigns) | +10–15% revenue |
| 🟡 Medium | Liquidate 49 overstocked products | Free up ~$200K working capital |
| 🟡 Medium | Expand Technology category marketing | +12% category revenue |
| 🟢 Low | Negotiate Standard Class shipping rates | -3% shipping cost |
| 🟢 Low | Seasonal Q4 inventory pre-build | Reduce stockouts by 40% |

---

## 📁 Project Structure

```
Retail-Business-Analytics/
│
├── 📂 Dataset/
│   ├── superstore_retail_data.csv     ← 10,000 row dataset
│   └── generate_dataset.py            ← Dataset generation script
│
├── 📂 SQL/
│   ├── 01_database_schema.sql         ← DDL + ER diagram description
│   ├── 02_data_cleaning.sql           ← ETL + validation
│   └── 03_analytics_queries.sql       ← 50+ analytics queries
│
├── 📂 Python/
│   └── retail_analytics_notebook.py   ← Complete analysis (≡ Jupyter notebook)
│
├── 📂 Tableau/
│   ├── Retail_Business_Analytics.twbx ← Packaged Tableau workbook
│   └── tableau_dashboard_spec.md      ← Dashboard design specification
│
├── 📂 Dashboard Images/               ← 24 exported chart images
│   ├── 01_kpi_overview.png
│   ├── 02_distributions.png
│   └── ... (24 total)
│
├── 📂 Reports/
│   └── Retail_Analytics_Report.md     ← Professional internship report
│
├── README.md                          ← This file
├── requirements.txt                   ← Python dependencies
└── .gitignore                         ← Standard Python gitignore
```

---

## Installation & Setup

### Prerequisites
- Python 3.10+
- MySQL 8.0+
- Tableau Desktop / Public 2023.1+

### 1. Clone the repository
```bash
git clone https://github.com/yourusername/Retail-Business-Analytics.git
cd Retail-Business-Analytics
```

### 2. Install Python dependencies
```bash
pip install -r requirements.txt
```

### 3. Set up MySQL database
```bash
mysql -u root -p < SQL/01_database_schema.sql
mysql -u root -p retail_analytics < SQL/02_data_cleaning.sql
mysql -u root -p retail_analytics < SQL/03_analytics_queries.sql
```

### 4. Run Python analysis
```bash
python Python/retail_analytics_notebook.py
# Or open as Jupyter Notebook (rename to .ipynb and add cell markers)
```

### 5. Open Tableau Dashboard
- Open `Tableau/Retail_Business_Analytics.twbx` in Tableau Desktop
- Or connect to your MySQL database using the connection parameters

---

## 🚀 Future Improvements

**Real-time pipeline** — Apache Kafka + Spark Streaming for live order ingestion
**Deep Learning forecast** — LSTM model for sequence-aware sales prediction
**Market basket analysis** — Apriori algorithm for product bundling recommendations
**NLP sentiment analysis** — Analyze customer reviews for product improvement signals
**Automated alerts** — Email/Slack alerts when KPIs breach thresholds
**Cloud deployment** — AWS RDS (MySQL) + S3 + QuickSight integration
**A/B test framework** — Measure discount strategy effectiveness statistically

---

##By

Guggulla Niharika
Final-Year B.Tech Computer Science Engineering 
Data Analytics Internship Project 
[GitHub]:(https://github.com/niha2005-ai)



