# E-Commerce Sales & Customer Behaviour Analysis

Sales performance, customer segmentation (RFM), and return analysis on **541,909** raw transactions from the **UCI Online Retail Dataset** (`2010-12-01` to `2011-12-09`) using **Python** and **PostgreSQL**.

---

## Key Metrics (Reconciled Across Python & PostgreSQL)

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
│   └── analysis.ipynb                # Python ETL, cleaning, EDA, RFM & charts
├── sql/
│   ├── schema.sql                    # PostgreSQL table DDL & \copy import
│   └── analysis.sql                  # Analytical SQL queries & reconciliation check
├── dashboard/
│   ├── sales_dashboard.png           # 1-page executive dashboard (300 DPI)
│   ├── monthly_revenue.png           # Monthly revenue trend (Dec 2011 partial flagged)
│   ├── top_products.png              # Top 10 products by gross revenue
│   ├── country_revenue.png           # Top 10 international markets (excl. UK)
│   └── rfm_segments.png              # Customer share vs. revenue share by RFM segment
├── insights.md                       # Business report, cleaning waterfall & recommendations
├── requirements.txt                  # Python dependencies
└── README.md                         # Project overview
```

---

## Highlights

- **Q4 Seasonality:** Revenue peaked in **November 2011** at **£1,453,265.98** (+31.63% MoM), with Sep–Nov driving **34.97%** of gross revenue.
- **RFM Concentration:** **Champions** (30.34% of customers, 1,315 buyers) generated **72.97%** (**£6.38M**) of identified customer revenue, while **267 At-Risk High Value** buyers (£417K historical spend) have been inactive for ~150 days.
- **Market Mix:** The **UK** accounts for **85.10%** (£8.73M) of revenue; **Netherlands** (£283.9K), **EIRE** (£276.1K), **Germany** (£205.4K), **France** (£184.7K), and **Australia** (£138.1K) lead international wholesale demand.
- **Return Drivers:** The **8.83%** (£905.0K) return rate is heavily impacted by two large bulk cancellations (`23843` at £168.5K and `23166` at £77.5K) plus `AMAZON FEE` (£235.3K) and `Manual` (£146.8K) adjustments.

Full methodology, cleaning waterfall, and recommendations are in [insights.md](insights.md).

---

## How to Run

1. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```
2. **Run Python ETL, EDA, RFM & Charts:**
   Open and run `notebooks/analysis.ipynb` to generate `data/processed/*.csv` and `dashboard/*.png`.
3. **Load & Query PostgreSQL:**
   ```bash
   createdb ecommerce_retail
   psql -d ecommerce_retail -f sql/schema.sql
   psql -d ecommerce_retail -c "\copy retail_sales FROM 'data/processed/cleaned_retail.csv' WITH (FORMAT csv, HEADER true, NULL '');"
   psql -d ecommerce_retail -f sql/analysis.sql
   ```
