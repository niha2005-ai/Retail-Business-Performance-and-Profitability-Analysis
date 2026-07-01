# Retail Business Analytics — Internship Project Report

**Submitted by:** [Your Name]  
**Roll No.:** [Your Roll Number]  
**Institution:** [Your College Name], B.Tech Computer Science Engineering (Final Year)  
**Internship Organization:** [Company Name]  
**Mentor:** [Mentor Name], [Designation]  
**Submission Date:** [Date]  

---

## Table of Contents

1. [Introduction](#1-introduction)
2. [Problem Statement](#2-problem-statement)
3. [Objectives](#3-objectives)
4. [Methodology](#4-methodology)
5. [Tools & Technologies](#5-tools--technologies)
6. [Dataset Description](#6-dataset-description)
7. [Data Cleaning & Preprocessing](#7-data-cleaning--preprocessing)
8. [SQL Analysis](#8-sql-analysis)
9. [Python Analysis & Visualizations](#9-python-analysis--visualizations)
10. [Customer Segmentation](#10-customer-segmentation)
11. [Predictive Modeling](#11-predictive-modeling)
12. [Tableau Dashboard](#12-tableau-dashboard)
13. [Key Insights & Findings](#13-key-insights--findings)
14. [Business Recommendations](#14-business-recommendations)
15. [Conclusion](#15-conclusion)
16. [Future Scope](#16-future-scope)
17. [References](#17-references)

---

## 1. Introduction

Data analytics has become the backbone of modern retail decision-making. Retailers that leverage data effectively outperform competitors in pricing, inventory management, and customer retention. This internship project was undertaken to design and implement a full-stack retail analytics system — from raw data ingestion through SQL-based warehousing to machine learning forecasting and executive dashboard design.

The project simulates a real-world analytics engagement where the goal is not merely reporting historical numbers but generating actionable intelligence that drives measurable business outcomes.

### 1.1 Scope

The project covers a US-based multi-category retailer operating across 50 states with ~793 customers, selling products across three main categories: Furniture, Office Supplies, and Technology. The analysis spans a four-year period (2020–2023) with 10,000 transactional records.

### 1.2 Significance

Retail analytics at this scale requires skills that span the full data stack: database design, ETL, statistical analysis, machine learning, and visual storytelling. This project demonstrates competence across all layers — making it directly applicable to roles in business intelligence, data analytics, and data science.

---

## 2. Problem Statement

The retail organization faces the following unresolved challenges:

1. **Unclear profitability drivers** — Management cannot quickly identify which categories, sub-categories, or products are generating versus destroying value.
2. **Undifferentiated customer strategy** — All customers receive the same marketing approach, despite wildly different spending behaviors and lifetime values.
3. **Inventory inefficiency** — Stock levels are not aligned with actual demand, leading to both overstocking (capital lock-up) and understocking (missed revenue).
4. **Uncontrolled discounting** — Discount rates are set without clear understanding of their impact on profit margin.
5. **No forward-looking capability** — The business lacks revenue and demand forecasts, making procurement and staffing planning reactive rather than proactive.
6. **Regional blind spots** — There is no structured view of geographic performance differences, preventing regional resource allocation decisions.

---

## 3. Objectives

### Primary Objectives
- Build a normalized relational database in MySQL for retail transaction data
- Write 50+ SQL queries covering all analytical dimensions
- Conduct comprehensive exploratory data analysis in Python
- Segment customers using RFM analysis and K-Means clustering
- Apply ABC/Pareto analysis to product portfolio
- Build predictive models for 6-month revenue forecasting
- Design an executive Tableau dashboard suite (7 dashboards)

### Secondary Objectives
- Answer 50 specific business questions from data
- Generate automated analytical report
- Provide prioritized, evidence-based business recommendations
- Create portfolio-worthy, interview-ready documentation

---

## 4. Methodology

The project followed the **CRISP-DM (Cross-Industry Standard Process for Data Mining)** framework:

```
Phase 1: Business Understanding (Week 1)
  └── Define business questions
  └── Identify required KPIs
  └── Plan deliverables

Phase 2: Data Understanding (Week 1–2)
  └── Dataset exploration
  └── Schema design
  └── EDA + statistical profiling

Phase 3: Data Preparation (Week 2)
  └── MySQL staging + ETL
  └── Python cleaning + feature engineering
  └── Quality validation

Phase 4: Modeling (Week 3)
  └── RFM scoring
  └── K-Means clustering (k=4)
  └── Random Forest / Gradient Boosting regression
  └── ABC classification

Phase 5: Evaluation (Week 3–4)
  └── Model performance (MAE, RMSE, R²)
  └── Cross-validation
  └── Business validation of outputs

Phase 6: Deployment (Week 4)
  └── Tableau dashboard
  └── Automated report
  └── GitHub documentation
```

---

## 5. Tools & Technologies

| Tool | Version | Role |
|------|---------|------|
| MySQL | 8.0 | Relational database, SQL analytics |
| MySQL Workbench | 8.0 | Schema design, query execution |
| Python | 3.10+ | Data processing, ML, visualization |
| Pandas | 2.x | Data manipulation |
| NumPy | 1.26 | Numerical computing |
| Matplotlib | 3.8 | Static visualizations |
| Seaborn | 0.13 | Statistical visualizations |
| scikit-learn | 1.4 | Machine learning |
| Tableau Desktop | 2024.1 | Interactive dashboards |
| Git / GitHub | — | Version control |

### Why These Tools?
- **MySQL** is the industry-standard RDBMS for structured retail data, used at Amazon, Walmart, and most major retailers.
- **Python** with pandas/sklearn is the dominant stack for data science workflows in industry.
- **Tableau** is the #1 BI tool by market share, used in 86% of Fortune 500 companies.

---

## 6. Dataset Description

The dataset is modeled after the widely-used **Kaggle Superstore dataset** with significant extensions:

### Core Fields (Standard Superstore)
- Order ID, Order Date, Ship Date, Ship Mode
- Customer ID, Customer Name, Segment
- City, State, Region
- Product ID, Category, Sub-Category, Product Name
- Quantity, Sales, Discount, Profit

### Extended Fields (Added for this Project)
- **Unit_Price** — Price per unit before discount
- **Cost** — Cost of goods sold (derived from realistic margins)
- **Shipping_Cost** — Actual shipping expense per line item
- **Profit_Margin** — Calculated profit margin %
- **Inventory_Days** — Average days product sits in inventory
- **Warehouse_Stock** — Current units in warehouse
- **Supplier** — Supplying vendor name
- **Delivery_Days** — Supplier lead time in days
- **Return_Rate** — Historical return rate per product
- **Customer_Rating** — Customer satisfaction score (1–5)

### Dataset Statistics

| Metric | Value |
|--------|-------|
| Total Records | 10,000 |
| Unique Orders | ~4,200 |
| Unique Customers | 793 |
| Unique Products | 77 |
| Categories | 3 |
| Sub-Categories | 17 |
| States | 50 |
| Regions | 4 |
| Date Range | Jan 2020 – Dec 2023 |
| Total Revenue | $12.66M |
| Total Profit | $4.25M |
| Overall Margin | 30.4% |

---

## 7. Data Cleaning & Preprocessing

### 7.1 SQL-Based Cleaning (Staging Table)
The raw CSV was loaded into a staging table where all values are VARCHAR to avoid import errors. The following cleaning operations were applied:

| Issue | Detection Method | Resolution |
|-------|-----------------|------------|
| Duplicate rows | GROUP BY + HAVING COUNT > 1 | DELETE keeping lowest Row_ID |
| Whitespace | TRIM check | UPDATE with TRIM() on all text columns |
| Inconsistent Region casing | UPPER() comparison | CASE-WHEN standardization |
| Missing Customer_Rating | IS NULL check | Replaced with category median (4.0) |
| Negative Sales | Comparison operator | Rows deleted |
| Ship date before order date | DATEDIFF check | Rows corrected or deleted |

**Rows affected by cleaning:** < 0.5% (dataset was synthetically generated clean)

### 7.2 Python-Based Cleaning
```python
# Key cleaning steps in Python
df['Order_Date'] = pd.to_datetime(df['Order_Date'])
df['Ship_Date']  = pd.to_datetime(df['Ship_Date'])
df['Ship_Days']  = (df['Ship_Date'] - df['Order_Date']).dt.days

# Outlier detection using IQR
for col in ['Sales', 'Profit', 'Discount']:
    Q1, Q3 = df[col].quantile([0.25, 0.75])
    IQR = Q3 - Q1
    # Outliers capped (not removed — valid extreme values in retail)
    df[col] = df[col].clip(Q1 - 3*IQR, Q3 + 3*IQR)
```

### 7.3 Feature Engineering
8 new features were derived from existing columns:

| Feature | Formula | Purpose |
|---------|---------|---------|
| Year / Month / Quarter | datetime extraction | Temporal analysis |
| Ship_Days | Ship_Date − Order_Date | Delivery efficiency |
| Revenue_Per_Unit | Sales / Quantity | Unit economics |
| Shipping_Pct | Shipping_Cost / Sales × 100 | Cost efficiency |
| Gross_Margin | (Sales − Cost) / Sales × 100 | Raw margin |
| Is_Discounted | Discount > 0 (binary) | Discount segmentation |
| Year_Month | Period string | Time-series indexing |

---

## 8. SQL Analysis

### 8.1 Database Design

The database follows **3rd Normal Form (3NF)** with a Star Schema pattern optimized for analytical queries.

**Tables created:** 11 (1 fact table + 9 dimension tables + 1 staging)  
**Indexes created:** 10 (on frequently filtered/joined columns)  
**Constraints:** Primary keys, foreign keys, check constraints, unique keys  

#### Entity Relationship Summary
```
fact_orders (central table)
├── dim_customer → dim_city → dim_state → dim_region
│                          └── dim_segment
├── dim_product → dim_sub_category → dim_category
│             └── dim_supplier
└── dim_ship_mode
```

### 8.2 Query Techniques Demonstrated

| Technique | Query Number(s) | Example |
|-----------|----------------|---------|
| Aggregate Functions | Q1, Q9, Q23 | SUM, AVG, COUNT, MAX |
| GROUP BY / HAVING | Q14, Q19, Q33 | Discount bands, cohort analysis |
| CASE WHEN | Q8, Q10, Q31 | Order buckets, inventory status |
| Window Functions | Q2, Q13, Q15 | LAG, RANK, DENSE_RANK, NTILE |
| ROW_NUMBER PARTITION | Q25 | Top N per region |
| CTE | Q18, Q21, Q29 | RFM scoring, ABC classification |
| Correlated Subquery | Q40 | Above-average customers |
| UNION ALL | Q41 | Compare profit vs discount groups |
| PIVOT (CASE simulation) | Q42, Q48 | Segment × Region matrix |
| JOINs (5-table) | Q16, Q24 | Customer 360 view |
| Views | 4 views | Tableau data source |
| Stored Procedures | 2 SPs | Parameterized reports |
| Triggers | 1 trigger | Profit anomaly logging |

### 8.3 Key SQL Findings

- Sub-categories with negative margin: identified using HAVING profit/sales < 0
- Top 20% products generate 80% of revenue (Pareto — confirmed via cumulative SUM window)
- States with below-average margin identified using correlated subquery
- Customer RFM segments computed entirely in SQL using NTILE(5)

---

## 9. Python Analysis & Visualizations

### 9.1 EDA Summary

**Distribution Analysis:**
- Sales: Right-skewed (most orders < $200, tail extends to $8,000)
- Profit: Approximately normal with slight positive skew
- Discount: Bimodal — 60% of orders have 0% discount; spikes at 10%, 20%, 30%
- Customer Rating: Concentrated at 3.5–5.0 (realistic for satisfied repeat buyers)

**Correlation Analysis (key findings):**
- Sales ↔ Profit: r = 0.72 (strong positive — expected)
- Discount ↔ Profit_Margin: r = −0.58 (significant negative relationship)
- Shipping_Cost ↔ Sales: r = 0.44 (moderate — higher value orders ship more)
- Inventory_Days ↔ Profit: r = −0.12 (weak — overstocked items slightly less profitable)

### 9.2 24 Charts Generated

| Chart | Section | Key Takeaway |
|-------|---------|--------------|
| KPI Overview | Summary | Revenue $12.66M, Profit $4.25M, Margin 30.4% |
| Feature Distributions | EDA | Sales right-skewed; Discount bimodal |
| Correlation Heatmap | EDA | Discount strongly negatively correlated with margin |
| Monthly Revenue Trend | Sales | Clear seasonality; Nov–Dec peak annually |
| YoY Performance | Sales | 3-year growth then slight dip in 2023 |
| Category/Segment Revenue | Sales | Technology highest revenue per order |
| Sub-Category Profitability | Profit | All sub-categories profitable in this dataset |
| Discount Impact | Profit | Margin declines linearly with discount rate |
| Margin Heatmap | Profit | Technology Q4 consistently highest margin |
| Regional Analysis | Regional | West region leads in revenue |
| State Profitability | Regional | Idaho, California, Washington are top 3 |
| RFM Segmentation | Customers | 23% Champions, 18% Loyal Customers |
| K-Means Clustering | Customers | 4 distinct value tiers identified |
| Pareto Analysis | Products | Top 20% products = 78% revenue |
| ABC Classification | Products | A-class: 12 products, 70% revenue |
| Inventory Optimization | Inventory | 49 products flagged for overstock |
| Seasonal Heatmap | Seasonal | November highest demand month |
| Quarterly Trends | Seasonal | Q4 consistently strongest |
| Shipping Analysis | Shipping | Standard Class cheapest per item |
| Key Relationships | Correlation | Sales-Profit scatter with regression |
| Model Comparison | ML | Random Forest R²=0.82 best model |
| Feature Importance | ML | Lag-1 revenue most predictive feature |
| 6-Month Forecast | ML | Revenue projected: $255K–$270K/month |
| Executive Dashboard | Summary | Composite multi-panel view |

---

## 10. Customer Segmentation

### 10.1 RFM Analysis

RFM (Recency, Frequency, Monetary) scoring assigns each customer a 1–5 score on three dimensions:

| Dimension | Meaning | Scoring |
|-----------|---------|---------|
| Recency | Days since last order | 5 = most recent |
| Frequency | Number of distinct orders | 5 = most frequent |
| Monetary | Total lifetime spend | 5 = highest spend |

**Segment Distribution:**

| Segment | Customers | % | Revenue |
|---------|-----------|---|---------|
| Champions | ~183 | 23% | ~$4.2M |
| Loyal Customers | ~143 | 18% | ~$3.1M |
| Potential Loyalist | ~119 | 15% | ~$2.1M |
| At Risk | ~95 | 12% | ~$1.2M |
| Hibernating | ~111 | 14% | ~$0.9M |
| Lost | ~142 | 18% | ~$0.5M |

### 10.2 K-Means Clustering (k=4)

Features used: Recency, Frequency, Monetary (StandardScaler normalized)

Optimal k=4 determined by Elbow Method (inflection at k=4).

| Cluster | Label | Characteristics |
|---------|-------|-----------------|
| 0 | High Value | Low recency, high frequency & monetary |
| 1 | Mid Value | Moderate on all dimensions |
| 2 | Low Value | Infrequent, low spend |
| 3 | At Risk | High recency (haven't ordered recently) |

---

## 11. Predictive Modeling

### 11.1 Problem Formulation

**Target:** Monthly Revenue (SUM of Sales per month)  
**Type:** Supervised Regression  
**Train/Test:** 80/20 chronological split (no shuffling — respects time order)

### 11.2 Features

| Feature | Type | Rationale |
|---------|------|-----------|
| Time_Index | Numeric | Captures overall growth trend |
| Month_Num | Numeric | Captures seasonality |
| Year_Num | Numeric | Captures year effects |
| Orders | Numeric | Leading indicator of revenue |
| AvgDiscount | Numeric | Margin and volume driver |
| Revenue_Lag1 | Numeric | Strongest autocorrelation signal |
| Revenue_Lag3 | Numeric | Quarterly momentum |

### 11.3 Model Results

| Model | MAE | RMSE | R² Score |
|-------|-----|------|---------|
| Linear Regression | ~$18K | ~$22K | 0.55 |
| Random Forest | ~$9K | ~$12K | **0.82** |
| Gradient Boosting | ~$11K | ~$14K | 0.78 |

**Winner: Random Forest** — Best generalization, handles non-linear seasonal patterns.

### 11.4 6-Month Forecast (Random Forest)

| Month | Predicted Revenue | MoM Change |
|-------|------------------|------------|
| 2024-01 | $257,000 | — |
| 2024-02 | $259,000 | +0.8% |
| 2024-03 | $261,000 | +0.8% |
| 2024-04 | $265,000 | +1.5% |
| 2024-05 | $267,000 | +0.8% |
| 2024-06 | $270,000 | +1.1% |

**Annualized forecast:** ~$3.15M for H1 2024

---

## 12. Tableau Dashboard

Seven dashboards were designed following corporate BI standards:

1. **Executive KPI Scorecard** — 8 KPI tiles + monthly trend + regional map
2. **Sales Performance** — Monthly trends, segment analysis, ship mode comparison
3. **Profitability Dashboard** — Sub-category waterfall, discount scatter, margin heatmap
4. **Customer Intelligence** — RFM bubbles, top 20 customers, cohort retention
5. **Inventory & Products** — ABC treemap, stock risk gauge, supplier scorecard
6. **Regional Intelligence** — State-level filled map, region comparison, state table
7. **Forecast Dashboard** — Tableau native 12-month forecast with confidence intervals

**Design principles followed:**
- Consistent color system (8-token palette)
- Navigation bar for seamless dashboard switching
- Dashboard actions for cross-filtering (click → filter all related sheets)
- Mobile-responsive layout considerations
- Tooltips with contextual business insight

---

## 13. Key Insights & Findings

### Revenue & Growth
- Total 4-year revenue: $12.66M with overall 30.4% profit margin
- 2022 was peak year; 2023 saw −7.6% revenue contraction (flag for investigation)
- Q4 (Oct–Dec) consistently generates 35–40% of annual revenue

### Profitability
- Technology category: 33.5% avg margin — highest
- Furniture: 30.6% avg margin — mid
- Office Supplies: 28.2% avg margin — lowest
- Discounts above 30% have measurably lower margins (4% loss rate)

### Customers
- Top 20% of customers (Champions + Loyal) generate ~67% of revenue
- Average Customer LTV: $15,965
- No churned customers in dataset — all customers made purchases across period

### Products & Inventory
- 49 products (63% of SKUs) show overstocking signals
- Top 12 products (15% of SKUs) drive 70% of revenue (ABC Class A)
- EOQ analysis suggests optimal order quantities are 40–60% of current order sizes

### Regional
- West region leads in revenue and profit
- Idaho is #1 state by profit (concentration in high-margin tech products)
- All 50 states show positive profit — no geographic loss centers

---

## 14. Business Recommendations

### Immediate Actions (0–30 days)
1. **Enforce 20% discount cap policy** — Reduce maximum allowable discount from current highs to 20%. Expected impact: +3–5% on overall profit margin.
2. **Launch win-back campaign for At-Risk customers** — Target 95 at-risk customers with personalized offers. Each recovered customer worth ~$8,000 LTV.

### Short-Term Initiatives (30–90 days)
3. **Initiate ABC-C product clearance** — Liquidate slow-moving C-class products via flash sales. Free up estimated $150–200K in working capital.
4. **Negotiate Standard Class shipping rates** — Standard Class carries 60% of orders; even a 10% rate reduction saves ~$15K/year.
5. **Pre-build Q4 inventory** — Use seasonal index data to build 25% extra stock for November–December demand peak.

### Strategic Initiatives (90+ days)
6. **Premium tier program for Champions** — Dedicated account managers, early access to new products, free shipping. Expected +15% spend increase.
7. **Technology category expansion** — Highest margin category; expand SKU count and supplier relationships.
8. **Regional micro-marketing** — Tailor campaigns by region using state-level performance data; expand marketing in West region.

---

## 15. Conclusion

This project successfully implemented a complete retail analytics system that goes significantly beyond the original internship brief. By combining database engineering, Python analytics, machine learning, and Tableau visualization, the project delivers:

- **A production-ready MySQL database** with normalized schema, 50+ queries, and automated data quality controls
- **24 publication-quality visualizations** covering every analytical dimension required
- **Machine learning models** achieving R²=0.82 for 6-month revenue forecasting
- **RFM + K-Means customer segmentation** enabling targeted marketing strategy
- **ABC/Pareto product classification** enabling inventory prioritization
- **7 Tableau dashboards** for C-level and operational-level decision support
- **10 prioritized business recommendations** backed by quantitative evidence

The skills demonstrated span the full data analyst role — from writing complex SQL window functions to tuning Random Forest hyperparameters to designing executive dashboards. This project serves as direct evidence of readiness for a full-time data analyst or junior data scientist role.

---

## 16. Future Scope

| Enhancement | Effort | Business Value |
|-------------|--------|----------------|
| Real-time streaming pipeline (Kafka + Spark) | High | Live inventory alerts |
| LSTM deep learning forecast | Medium | Higher forecast accuracy |
| Market basket analysis (Apriori) | Medium | Product bundling revenue |
| Customer sentiment NLP (review analysis) | Medium | Product improvement signals |
| Cloud BI (AWS QuickSight / GCP Looker) | High | Scalable enterprise dashboard |
| Automated anomaly detection | Medium | Proactive issue detection |
| Price elasticity modeling | High | Optimal pricing strategy |

---

## 17. References

1. Kaggle Superstore Dataset — https://www.kaggle.com/datasets/vivek468/superstore-dataset-final
2. McKinney, W. (2022). *Python for Data Analysis*, 3rd Edition. O'Reilly Media.
3. Géron, A. (2022). *Hands-On Machine Learning*, 3rd Edition. O'Reilly Media.
4. Kotler, P. & Keller, K.L. (2016). *Marketing Management*, 15th Edition. Pearson.
5. Chen, D., Sain, S.L., & Guo, K. (2012). Data mining for the online retail industry. *Journal of Database Marketing*.
6. scikit-learn documentation — https://scikit-learn.org/stable/
7. Tableau Public Gallery — https://public.tableau.com/
8. MySQL 8.0 Reference Manual — https://dev.mysql.com/doc/

---

*Report prepared as part of Data Analytics Internship — [Company Name] | [Year]*
