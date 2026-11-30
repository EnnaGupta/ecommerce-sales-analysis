# E-Commerce Sales & Customer Behaviour Analysis

An end-to-end Data Analytics portfolio project analyzing **541,909** raw transactions from the **UCI Online Retail Dataset** (`2010-12-01` to `2011-12-09`) using **Python**, **PostgreSQL**, and **Data Visualization** to uncover revenue drivers, customer RFM segments, return hotspots, and actionable growth recommendations.

---

## Key Performance Indicators (Reconciled Python & PostgreSQL)

| KPI | Value |
| --- | --- |
| **Gross Merchandise Revenue** | **£10,254,958.68** |
| **Returns & Cancellations** | **£905,041.79** (8.83% Return Rate) |
| **Net Revenue** | **£9,349,916.89** |
| **Total Cleaned Orders** | **19,776** (522,710 line items) |
| **Unique Identified Customers** | **4,334** |
| **Mean / Median AOV** | **£518.56 / £302.34** |
| **Repeat Customer Rate** | **65.27%** (2,829 repeat buyers) |

---

## Executive Dashboard

![Executive Sales & Customer Behaviour Dashboard](dashboard/sales_dashboard.png)

---

## Project Structure

```text
ecommerce-sales-analysis/
├── data/
│   ├── raw/
│   │   └── Online Retail.xlsx        # Original UCI dataset (541,909 rows)
│   └── processed/
│       ├── cleaned_retail.csv        # 522,710 cleaned positive merchandise sales
│       ├── returns_retail.csv        # 9,252 cancelled/returned transactions
│       └── rfm_segments.csv          # 4,334 customer-level RFM scores & segments
├── notebooks/
│   └── analysis.ipynb                # Full Python ETL, Cleaning, EDA, RFM & Charts
├── sql/
│   ├── schema.sql                    # PostgreSQL DDL & \copy import script
│   └── analysis.sql                  # 7 analytical SQL queries + reconciliation
├── dashboard/
│   ├── sales_dashboard.png           # Executive 1-page dashboard (300 DPI)
│   ├── monthly_revenue.png           # Monthly revenue trend with Nov peak & Dec partial flag
│   ├── top_products.png              # Top 10 products by gross revenue
│   ├── country_revenue.png           # Top 10 international markets (excl. UK)
│   └── rfm_segments.png              # Customer share vs. revenue share by RFM segment
├── insights.md                       # Executive report, cleaning waterfall & interview Q&A
├── requirements.txt                  # Python dependencies
├── PROJECT_INSTRUCTIONS.md           # Project specification
└── README.md                         # Portfolio overview
```

---

## Key Insights

1. **Q4 Seasonality Peak:** Revenue peaked in **November 2011** at **£1,453,265.98** (+31.63% MoM), with Sep–Nov generating **34.97%** of annual gross revenue.
2. **RFM Pareto Concentration:** **Champions** (30.34% of customers, 1,315 buyers) drive **72.97%** (**£6.38M**) of identified customer revenue, while **267 At-Risk High Value** customers (£417K historical spend) have been inactive for ~150 days.
3. **UK Concentration vs. B2B International:** The **UK** accounts for **85.10%** (£8.73M) of revenue, while **Netherlands** (£283.9K), **EIRE** (£276.1K), **Germany** (£205.4K), **France** (£184.7K), and **Australia** (£138.1K) show high-AOV wholesale potential.
4. **Return Hotspots:** **8.83%** (£905.0K) return rate is heavily driven by two massive bulk cancellations (`23843` at £168.5K and `23166` at £77.5K) plus `AMAZON FEE` (£235.3K) and `Manual` (£146.8K) adjustments.

See [insights.md](insights.md) for the full Data Cleaning Waterfall, Business Problems, Quantified Recommendations, and Interview Readiness Q&A.

---

## How to Reproduce

1. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```
2. **Run Python ETL, EDA, RFM & Charts:**
   Execute `notebooks/analysis.ipynb` to generate `data/processed/*.csv` and `dashboard/*.png`.
3. **Load & Query PostgreSQL:**
   ```bash
   createdb ecommerce_retail
   psql -d ecommerce_retail -f sql/schema.sql
   psql -d ecommerce_retail -c "\copy retail_sales FROM 'data/processed/cleaned_retail.csv' WITH (FORMAT csv, HEADER true, NULL '');"
   psql -d ecommerce_retail -f sql/analysis.sql
   ```
