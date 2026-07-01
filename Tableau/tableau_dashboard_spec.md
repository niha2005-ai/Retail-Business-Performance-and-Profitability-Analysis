# Tableau Dashboard Design Specification
## Retail Business Analytics — Executive Dashboard Suite

---

## Color Palette & Design System

| Token | Hex | Usage |
|-------|-----|-------|
| Primary Blue | `#2563EB` | Revenue metrics, main bars |
| Success Green | `#16A34A` | Profit, positive KPIs |
| Danger Red | `#DC2626` | Losses, alerts |
| Amber | `#D97706` | Neutral / caution |
| Purple | `#7C3AED` | Segments, clusters |
| Teal | `#0891B2` | Regions, maps |
| Background | `#F8FAFC` | Dashboard background |
| Text | `#1E293B` | All labels and headers |

**Font:** Tableau Book 12pt for labels, Tableau Bold 16pt for KPIs  
**Grid:** Minimal — use white space as separator  
**Borders:** 1px `#E2E8F0` on containers  

---

## Dashboard 1: Executive KPI Scorecard

**Purpose:** C-level at-a-glance view of business health  
**Size:** 1400 × 900px  

### Layout

```
┌─────────────────────────────────────────────────────────────┐
│  RETAIL ANALYTICS  |  [Year Filter] [Region Filter] [Seg]  │
├──────┬──────┬──────┬──────┬──────┬──────┬──────┬───────────┤
│ Rev  │Profit│Margin│Orders│ AOV  │ Disc │ Ship │  Cust     │
│ KPI  │ KPI  │ KPI  │ KPI  │ KPI  │ KPI  │ KPI  │  KPI      │
├──────┴──────┴──────┴──────┼──────┴──────┴──────┴───────────┤
│   Monthly Revenue Line    │    Revenue by Category Donut    │
│   (with forecast band)    │    + Profit by Segment          │
├───────────────────────────┼─────────────────────────────────┤
│  Regional Map (filled)    │   Top 10 Customers Bar          │
│  Color = Profit Margin    │   + YoY Growth Bullet Charts    │
└───────────────────────────┴─────────────────────────────────┘
```

### KPI Tiles (8 tiles, Row 1)
Each tile contains:
- **Metric name** (12pt gray)
- **Current value** (28pt bold, colored)
- **vs LY delta** (10pt, green/red arrow)

| Tile | Metric | Calculation | Format |
|------|--------|-------------|--------|
| 1 | Total Revenue | SUM([Sales]) | $#,##0.0M |
| 2 | Total Profit | SUM([Profit]) | $#,##0.0K |
| 3 | Profit Margin | SUM([Profit])/SUM([Sales]) | #.##% |
| 4 | Total Orders | COUNTD([Order ID]) | #,##0 |
| 5 | Avg Order Value | SUM([Sales])/COUNTD([Order ID]) | $#,##0 |
| 6 | Avg Discount | AVG([Discount]) | #.##% |
| 7 | Shipping Cost | SUM([Shipping Cost]) | $#,##0 |
| 8 | Active Customers | COUNTD([Customer ID]) | #,##0 |

### Monthly Revenue Chart (bottom-left)
- **Mark type:** Line + area  
- **X:** MONTH(Order Date)  
- **Y:** SUM(Sales) with dual axis SUM(Profit)  
- **Reference line:** Average  
- **Forecast:** Enable Tableau's built-in forecast (12 periods)  
- **Color:** Blue for revenue, Green for profit  

### Category Donut (bottom-right top)
- **Mark type:** Pie  
- **Dimension:** Category  
- **Measure:** SUM(Sales)  
- **Label:** Category name + % of total  
- **Show in tooltip:** Profit, Margin %  

### Regional Filled Map
- **Mark type:** Filled Map  
- **Geographic role:** State → State/Province  
- **Color:** SUM(Profit) — diverging Red-White-Blue  
- **Tooltip:** State, Revenue, Profit, Margin %, Top Product  
- **Filter action:** Click state → filters all other charts  

---

## Dashboard 2: Sales Performance Dashboard

**Sheets required:**

### Sheet 2a: Monthly Sales Trend (Line)
```
ROWS: SUM([Sales]), SUM([Profit])
COLS: MONTH([Order Date])
PAGES: YEAR([Order Date])
Dual Axis: Yes (synchronized)
Analytics: Trend line, Average reference line
```

### Sheet 2b: Sales by Sub-Category (Bar — sorted desc)
```
ROWS: [Sub-Category]
COLS: SUM([Sales])
Color: [Category]
Sort: Descending by SUM([Sales])
Reference line: Average
```

### Sheet 2c: Category × Quarter Heat Map
```
ROWS: [Category]
COLS: QUARTER([Order Date])
Color: SUM([Sales]) — sequential Blue
Label: SUM([Sales]) formatted as $#K
```

### Sheet 2d: Ship Mode Analysis
```
Mark: Bar
Dimension: Ship Mode
Measures: SUM(Shipping Cost) / SUM(Sales) [dual axis]
Color: Ship Mode
```

**Dashboard Filters (apply to all sheets):**
- Year (multiple select)
- Region (dropdown)
- Category (checkbox)
- Segment (radio)

**Dashboard Actions:**
- Highlight Action: Select category → highlight same category in all charts
- Filter Action: Click region on map → filter all sheets
- URL Action: Click customer name → open customer detail sheet

---

## Dashboard 3: Profitability Dashboard

### Sheet 3a: Profit Waterfall by Sub-Category
```
ROWS: [Sub-Category] (sorted by SUM([Profit]))
COLS: SUM([Profit])
Color: IF SUM([Profit]) > 0 THEN "Profitable" ELSE "Loss" END
Reference line: 0
```

### Sheet 3b: Discount vs Profit Scatter
```
MARK: Circle
X: AVG([Discount]) * 100
Y: SUM([Profit])
Size: SUM([Sales])
Color: [Category]
Trend line: Linear per category
```
**Calculated Field — Discount Band:**
```
IF [Discount] = 0     THEN "0% No Discount"
ELSEIF [Discount] <= 0.10 THEN "1–10%"
ELSEIF [Discount] <= 0.20 THEN "11–20%"
ELSEIF [Discount] <= 0.30 THEN "21–30%"
ELSEIF [Discount] <= 0.50 THEN "31–50%"
ELSE "51%+ Deep Discount"
END
```

### Sheet 3c: Margin Trend (Line)
```
X: MONTH(Order Date) with Year color
Y: AVG([Profit Margin])
Reference band: 20%–30% (healthy zone)
```

### Sheet 3d: Profitability Score Card (Text table)
```
ROWS: Category, Sub-Category
COLS: SUM(Sales), SUM(Profit), AVG(Profit Margin), AVG(Discount)
Conditional formatting:
  - Profit Margin < 10%: Red background
  - Profit Margin 10–20%: Amber
  - Profit Margin > 20%: Green
```

---

## Dashboard 4: Customer Intelligence Dashboard

### Sheet 4a: RFM Segment Bubble Chart
```
X: Recency (AVG)
Y: Frequency (AVG)
Size: Monetary (SUM)
Color: RFM Segment
Label: RFM Segment name
```
**Calculated Fields (must create in Tableau):**
```
[Recency Days] = DATEDIFF('day', {FIXED [Customer ID]: MAX([Order Date])}, TODAY())
[Frequency]    = {FIXED [Customer ID]: COUNTD([Order ID])}
[Monetary]     = {FIXED [Customer ID]: SUM([Sales])}
```

### Sheet 4b: Top 20 Customers (Horizontal Bar)
```
ROWS: Customer Name (top 20 by SUM Sales filter)
COLS: SUM(Sales) with reference line
Color: Segment
Tooltip: Revenue, Profit, Orders, Last Order Date
```

### Sheet 4c: Customer Cohort Retention (Cross-tab)
```
ROWS: First Order Year
COLS: Year Number (1, 2, 3...)
Measure: Retention Rate (LOD)
Color: Sequential Blue
```
**Retention LOD:**
```
[Cohort Year] = {FIXED [Customer ID]: MIN(YEAR([Order Date]))}
[Retention]   = COUNTD(IF YEAR([Order Date]) - [Cohort Year] = [Year Param] THEN [Customer ID] END)
              / COUNTD(IF [Cohort Year] = MIN([Cohort Year]) THEN [Customer ID] END)
```

### Sheet 4d: Customer Segment Revenue Trend
```
ROWS: SUM(Sales)
COLS: QUARTER(Order Date)
Color: Segment
Mark: Line with markers
```

---

## Dashboard 5: Inventory & Product Dashboard

### Sheet 5a: ABC Classification Treemap
```
MARK: Square (Treemap via size)
Dimension: Sub-Category → Product Name
Size: SUM([Sales])
Color: ABC Class (A=Green, B=Amber, C=Red)
```
**ABC Class Calculated Field:**
```
IF RUNNING_SUM(SUM([Sales])) / TOTAL(SUM([Sales])) <= 0.70 THEN "A - High Value"
ELSEIF RUNNING_SUM(SUM([Sales])) / TOTAL(SUM([Sales])) <= 0.90 THEN "B - Medium"
ELSE "C - Low Value"
END
```
*(Apply to: Table — Across then Down, computed by Product Name sorted by Sales desc)*

### Sheet 5b: Inventory Days vs Revenue (Scatter)
```
X: AVG([Inventory Days])
Y: SUM([Sales])
Color: [Category]
Reference lines: X=60 (target), X=90 (warning)
Size: SUM([Profit])
Quadrant labels via annotation:
  TL = "Slow Moving, High Revenue → Reduce Stock"
  TR = "Overstocked → Clearance Needed"
  BL = "Dead Stock → Discontinue"
  BR = "Healthy Turnover"
```

### Sheet 5c: Stock Risk Gauge (Bar)
```
ROWS: Product Name
COLS: [Warehouse Stock] vs [Reorder Point]
Color: IF [Warehouse Stock] < [Reorder Point] THEN "Stockout Risk" ELSE "Safe" END
Sort: Ascending by [Warehouse Stock] - [Reorder Point]
Top N Filter: Bottom 20 (most at risk)
```

### Sheet 5d: Supplier Scorecard (Text Table)
```
ROWS: Supplier
COLS: Avg Delivery Days, Avg Return Rate, Revenue, Profit, Customer Rating
Color encode each metric:
  Delivery Days > 10: Red | 5–10: Amber | < 5: Green
  Return Rate > 8%: Red | 3–8%: Amber | < 3%: Green
```

---

## Dashboard 6: Regional Intelligence Dashboard

### Sheet 6a: State-Level Profit Map
- **Map type:** Filled map, US only
- **Color:** SUM(Profit) — Red-White-Green diverging at 0
- **Tooltip:** State, Revenue, Profit, Margin, Top Category
- **Filter:** Region parameter → filters state list

### Sheet 6b: Region × Category Revenue (Stacked Bar)
```
ROWS: Region
COLS: SUM(Sales)
Color: Category
Mark: Stacked Bar
Sorted: Descending
```

### Sheet 6c: State Performance Table (with Sparklines)
```
ROWS: State
COLS: Revenue, Profit, Margin %, Orders, Avg Discount
Mini sparkline: Monthly revenue trend per state (using MIN/MAX Gantt trick)
Highlight: Top 5 green, Bottom 5 red
```

### Sheet 6d: Regional YoY Comparison
```
ROWS: SUM(Sales)
COLS: YEAR(Order Date)
Color: Region
Mark: Line with markers
```

---

## Dashboard 7: Forecast Dashboard

### Sheet 7a: Revenue Forecast (Tableau Native)
```
ROWS: SUM(Sales)
COLS: MONTH(Order Date)
Enable: Analysis → Forecast → Show Forecast
Forecast length: 12 months
Model: Automatic (Tableau selects best)
Show: Prediction intervals (90%)
```

### Sheet 7b: Category-Level Forecast
```
Same as 7a but filtered per Category
Use parameter to switch: [Category Parameter]
```

### Sheet 7c: Forecast Summary Table
```
Columns: Period, Predicted Revenue, Lower CI, Upper CI, vs Actual
Source: Forecast measure fields
```

---

## Parameters to Create

| Parameter | Type | Values | Used In |
|-----------|------|--------|---------|
| Year | Integer | 2020–2024 | All dashboards |
| Top N Customers | Integer | 5–50 | Customer dashboard |
| Category Selector | String | All categories | Forecast dashboard |
| Metric Selector | String | Revenue/Profit/Margin | Dynamic charts |

---

## Navigation Setup

Create a **Navigation Bar** sheet (400×60px, no headers):
- Buttons: Executive | Sales | Profit | Customer | Inventory | Region | Forecast
- Use **Dashboard Action → Navigate** for each button
- Color active page button with Primary Blue, inactive with #94A3B8

---

## Calculated Fields Reference

```
// Profit Margin %
[Profit Margin %] = SUM([Profit]) / SUM([Sales])

// YoY Revenue Growth
[YoY Growth %] = (SUM([Sales]) - LOOKUP(SUM([Sales]), -DATEPART('year',[Order Date]))) 
                  / ABS(LOOKUP(SUM([Sales]), -DATEPART('year',[Order Date])))
// (use Table Calculation: Year over Year)

// CLV Score (simple)
[CLV] = {FIXED [Customer ID]: SUM([Sales])}

// Days to Ship
[Ship Days] = DATEDIFF('day', [Order Date], [Ship Date])

// Discount Band (see Sheet 3b)

// ABC Class (see Sheet 5a)

// Loss Flag
[Loss Flag] = IF [Profit] < 0 THEN "Loss" ELSE "Profitable" END

// Inventory Risk
[Inv Risk] = IF [Inventory Days] > 120 THEN "Overstocked"
             ELSEIF [Inventory Days] < 30 THEN "Understocked"
             ELSE "Healthy" END
```

---

## Export & Sharing Instructions

1. Publish to **Tableau Public** (free) or **Tableau Server**
2. Embed URL in GitHub README using `<img>` or link
3. Export static screenshots at 1400×900 into `/Dashboard Images/`
4. Save `.twbx` packaged workbook in `/Tableau/` folder
5. Recommended filename: `Retail_Business_Analytics_v1.twbx`
