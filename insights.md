# Executive Business Report & Data Cleaning Policy

**Project:** UK Online Retail — Sales Performance, Customer Behaviour & Product Analysis  
**Dataset:** UCI Online Retail Dataset (`2010-12-01` to `2011-12-09`)  
**Tools:** Python (`pandas`, `numpy`, `matplotlib`, `seaborn`), PostgreSQL (`psql`)

---

## 1. Executive Summary & KPI Table

Between December 1, 2010 and December 9, 2011, the company generated **£10,254,958.68** in gross merchandise revenue across **19,776** orders and **522,710** cleaned line items. After accounting for **£905,041.79** in cancelled/returned transactions (**8.83%** return rate), net revenue stood at **£9,349,916.89**.

| Metric | Value | Scope & Notes |
| --- | --- | --- |
| **Gross Merchandise Revenue** | **£10,254,958.68** | Cleaned positive merchandise sales (`cleaned_retail.csv`, 522,710 rows) |
| **Returns & Cancellations** | **£905,041.79** | Separated into `returns_retail.csv` (9,252 rows) |
| **Net Revenue** | **£9,349,916.89** | Gross Merchandise Revenue minus Returns |
| **Return Rate (%)** | **8.83%** | `ReturnValue / GrossRevenue` |
| **Total Orders** | **19,776** | Distinct `InvoiceNo` in `cleaned_retail.csv` |
| **Unique Customers** | **4,334** | Distinct non-null `CustomerID` in `cleaned_retail.csv` |
| **Mean AOV** | **£518.56** | Skewed upward by wholesale/bulk orders |
| **Median AOV** | **£302.34** | Typical order value (`PERCENTILE_CONT(0.5)`) |
| **Repeat Customer Rate** | **65.27%** | 2,829 of 4,334 identified customers placed $\ge 2$ orders |
| **Guest / Unidentified Rows** | **25.14%** | 131,427 rows (£1,511,045.04, 14.73% of gross revenue) |

> **Cross-Tool Reconciliation:** PostgreSQL (`sql/analysis.sql`, Query 0) matches Python (`cleaned_retail.csv`) to the exact cent: `522,710` rows, `19,776` orders, `4,334` unique customers, and `£10,254,958.68` gross revenue.

---

## 2. Data Cleaning Policy & Waterfall Table

Every transformation was applied sequentially and logged to ensure full auditability:

| Stage | Row Count | Rows Removed | Total Revenue (£) | Revenue Delta (£) | Policy Rationale |
| --- | ---: | ---: | ---: | ---: | --- |
| **1. Raw Dataset** | 541,909 | — | £9,747,747.93 | — | Baseline UCI Online Retail export |
| **2. Drop Exact Duplicates** | 536,641 | 5,268 | £9,726,006.95 | -£21,740.98 | Remove identical system double-entries (`keep='first'`) |
| **3. Remove `UnitPrice <= 0`** | 534,129 | 2,512 | £9,748,131.07 | +£22,124.12 | Exclude zero-price freebies/damaged stock and negative bad-debt adjustments |
| **4. Separate Returns (`C`/`A` or `Qty <= 0`)** | 524,877 | 9,252 | £10,631,048.74 | +£882,917.67 | Isolate cancellations into `returns_retail.csv` (£905,041.79) for return-rate tracking |
| **5. Exclude Non-Product `StockCode`s** | **522,710** | **2,167** | **£10,254,958.68** | **-£376,090.06** | Remove `POST` (1,126), `DOT` (706), `M` (316), `BANK CHARGES` (12), `PADS` (3), `AMAZONFEE` (2), `S` (2) so fees/postage do not pollute product rankings |

### Key Cleaning Decisions
- **Preserving Null `CustomerID`s in Sales:** 131,427 cleaned rows (25.14%) lack a `CustomerID`, representing **£1,511,045.04** (14.73% of gross revenue). Dropping them would severely understate total sales. Instead, we flag them with `has_customer_id = False` and filter `CustomerID IS NOT NULL` only for customer-level analyses (Unique Customers, Top 10 Customers, Repeat Rate, RFM).
- **Canonical Descriptions:** Each `StockCode` was mapped to its most frequent (mode) non-null `Description` so that 4,070 stock codes do not fragment across 4,223 description variants.

---

## 3. Five Key Findings

1. **Strong Q4 Seasonality with a November Peak:** Monthly gross revenue surged from a February low of **£508,081.54** (1,093 orders) to a peak of **£1,453,265.98** in **November 2011** (2,751 orders, **+31.63%** MoM over October's £1,104,030.92). September–November alone generated **£3,586,542.28** (**34.97%** of total gross revenue). *(Note: December 2011 contains only 9 days of data — £614,699.25 across 816 orders — and is flagged as a partial month.)*
2. **Pareto Revenue Concentration in "Champions" RFM Segment:** Out of 4,334 identified customers, **1,315 Champions** (30.34% of customers) generated **£6,380,072.75** (**72.97%** of identified customer revenue), averaging **9.34 orders** and **£4,851.77** per customer with a mean recency of **17.0 days**. Conversely, **468 Lost / One-Time** customers (10.80%) contributed just **1.34%** (£116,751.07).
3. **Extreme Domestic Concentration (UK = 85.10%):** The **United Kingdom** accounted for **£8,726,607.03** (**85.10%** of gross revenue, 17,901 orders). The top 5 international markets — **Netherlands** (£283,889.34, 2.77%), **EIRE** (£276,090.86, 2.69%), **Germany** (£205,381.15, 2.00%), **France** (£184,679.00, 1.80%), and **Australia** (£138,103.81, 1.35%) — represent high-AOV wholesale/B2B-like accounts (e.g., Customer `14646` in the Netherlands spent **£279,138.02** across 72 orders).
4. **Wholesale/Bulk Order Skew (Mean AOV £518.56 vs. Median £302.34):** Mean AOV is **71.5%** higher than Median AOV because bulk B2B orders pull the right tail. Top products by revenue include **REGENCY CAKESTAND 3 TIER** (**£174,156.54**, 13,851 units) and **PAPER CRAFT , LITTLE BIRDIE** (**£168,469.60**, 80,995 units), alongside high-volume staples like **JUMBO BAG RED RETROSPOT** (48,371 units, £94,159.81).
5. **Mid-Week & Mid-Day Ordering Peak:** Order volume and revenue peak on **Thursday** (**£2,133,716.60**, 4,209 orders) and **Tuesday** (**£2,086,292.87**, 3,511 orders), while **Sunday** is the lowest (£798,811.50, 2,203 orders) and **Saturday** has zero recorded orders — confirming a predominantly B2B/trade-buyer operating rhythm. Peak hours are **10:00–15:00**, led by **12:00** (£1,413,961.32, 3,205 orders).

---

## 4. Three Business Problems Identified

1. **Geographic Concentration Risk:** With **85.10%** of revenue tied to the UK, the business is heavily exposed to UK macroeconomic shifts, domestic shipping disruptions, or local demand slowdowns, while high-potential European markets (Germany, France, Netherlands, EIRE) remain under-penetrated (<3% each).
2. **High-Value Bulk Cancellations & Fee Leakage (`8.83%` Return Rate):** Total cancelled/returned value reached **£905,041.79**. Notably, two single bulk-order cancellations — **PAPER CRAFT , LITTLE BIRDIE** (`23843`, **£168,469.60**) and **MEDIUM CERAMIC TOP STORAGE JAR** (`23166`, **£77,479.64**) — account for **27.18%** of all return value, alongside **£235,281.59** in `AMAZON FEE` and **£146,784.46** in `Manual` adjustments.
3. **Churn Risk in High-Value Segment (`At-Risk High Value`):** **267 At-Risk High Value** customers (6.16% of customers) have high historical spend (avg **£1,562.11**) but haven't purchased in an average of **149.8 days** — representing **£417,083.24** in historical revenue at risk of permanent churn.

---

## 5. Three Actionable Recommendations

| # | Owner | Action | Quantified Expected Impact |
| --- | --- | --- | --- |
| **1** | **CRM & Lifecycle Marketing** | Launch a targeted win-back campaign (tiered B2B restock incentives + dedicated account outreach) for the **267 At-Risk High Value** customers (avg 149.8 days inactive) and **852 Loyal Customers** (avg 94.6 days inactive). | Reactivating **20–25%** of At-Risk High Value customers at their historical £1,562.11 average spend recovers **£83,400–£104,300** in annual revenue. |
| **2** | **Operations & Finance** | Implement pre-fulfillment confirmation gates (deposit/credit verification) for bulk orders exceeding **£10,000** or **5,000 units** to prevent massive single-invoice cancellations (like `23843` and `23166`), and audit `AMAZON FEE` (£235.3K) and `Manual` (£146.8K) chargebacks. | Cutting bulk merchandise cancellations by **50%** reduces return leakage by **~£123,000/year** and improves inventory forecasting accuracy. |
| **3** | **International Growth / Sales** | Expand B2B wholesale account acquisition in **Netherlands, EIRE, Germany, France, and Australia** (currently £1.09M combined, 10.61% of revenue) using localized trade catalogs and volume-tier pricing modeled on top wholesale accounts (`14646`, `14911`, `12415`). | Increasing international share from **14.90%** to **20.0%** adds **~£650,000+** in incremental gross revenue while diversifying UK concentration risk. |

---

## 6. Limitations & Next Steps

- **No COGS / Margin Data:** The dataset contains `UnitPrice` and `Quantity` but no Cost of Goods Sold (COGS), shipping cost, or marketing spend. All financial metrics measure **Revenue**, not **Profit**.
- **25.14% Unidentified Transactions:** 131,427 rows (£1.51M) lack `CustomerID`, preventing full customer-level attribution for guest checkouts.
- **Partial Final Month & 1-Year Window:** December 2011 only covers Dec 1–9 (9 days), and a 12-month + 9-day window limits multi-year YoY seasonality validation.
- **Next Steps:** Integrate ERP COGS data for gross margin analysis, enforce `CustomerID` capture at checkout, and deploy automated monthly RFM cohort tracking in PostgreSQL.

---

## 7. Interview Readiness Checklist

1. **Why did you separate (not blindly delete) cancelled `'C'` invoices?**  
   Blindly deleting `'C'` invoices would hide return rates and overstate net performance. Separating them into `returns_retail.csv` lets us calculate **Gross Revenue (£10.25M)**, **Return Value (£905.0K)**, **Net Revenue (£9.35M)**, and **Return Rate (8.83%)**, and diagnose specific return hotspots (like the £168.5K bulk cancellation on `23843`).
2. **How did you handle missing `CustomerID`s without losing 25% of revenue?**  
   We retained all valid sales rows in `cleaned_retail.csv` (preserving £1.51M / 14.73% of gross revenue from guest checkouts) and added a `has_customer_id` boolean flag. We only filtered `CustomerID IS NOT NULL` for customer-centric metrics (4,334 unique customers, 65.27% repeat rate, Top 10 Customers, and RFM).
3. **Why did you report both Mean and Median AOV?**  
   Order values are heavily right-skewed by B2B/wholesale bulk orders (up to £168K+ in a single invoice). **Mean AOV (£518.56)** reflects total revenue divided by orders, while **Median AOV (£302.34)** represents the typical order without outlier distortion.
4. **What is the difference between Revenue and Profit, and why can't we calculate Profit here?**  
   **Revenue** is top-line sales (`Quantity * UnitPrice`), whereas **Profit** is `Revenue - COGS - Operating/Fulfillment Costs`. Because the UCI dataset lacks unit cost (COGS), shipping expenses, and fees per order, only Gross/Net Revenue can be computed.
5. **Why did you use a line chart for monthly trends and horizontal bar charts for products/countries?**  
   Line charts naturally show continuity, trend direction, and seasonality over ordered time intervals. Horizontal bar charts make long categorical labels (product descriptions, country names) immediately legible without overlapping rotated text.
6. **Why did you annotate/exclude Dec 2011 in MoM comparisons?**  
   December 2011 only has 9 days of data (`2011-12-01` to `2011-12-09`), so comparing it directly to full 30-day November would falsely show a `-57.7%` collapse. Flagging `is_partial_month` and plotting it with a dashed/annotated marker prevents executive misinterpretation.
7. **What additional data would you request to improve this analysis?**  
   Unit-level **COGS** (for gross margin), **acquisition channel / marketing spend** (for CAC and LTV:CAC), **customer registration/account type** (B2B vs. B2C), **shipping & return reason codes**, and **multi-year history** (for true YoY seasonality).
