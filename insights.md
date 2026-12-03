# E-Commerce Sales & Customer Behaviour Analysis

**Period:** December 1, 2010 – December 9, 2011  
**Dataset:** UCI Online Retail Dataset (UK-based online retailer)  
**Tools:** Python (`pandas`, `numpy`, `matplotlib`, `seaborn`), PostgreSQL (`psql`)

---

## 1. Executive Summary

Between December 2010 and early December 2011, the business brought in **£10,254,406.83** in gross merchandise sales across **19,776** orders (**522,708** cleaned line items). After accounting for **£905,041.79** in cancelled and returned orders (**8.83%** return rate), net revenue came to **£9,349,365.04**.

| Metric | Value | Notes |
| --- | --- | --- |
| **Gross Merchandise Revenue** | **£10,254,406.83** | Cleaned positive product sales (`cleaned_retail.csv`, 522,708 rows) |
| **Returns & Cancellations** | **£905,041.79** | Isolated in `returns_retail.csv` (9,252 rows) |
| **Net Revenue** | **£9,349,365.04** | Gross revenue minus returns |
| **Return Rate** | **8.83%** | Return value / gross revenue |
| **Total Orders** | **19,776** | Distinct `InvoiceNo` |
| **Unique Customers** | **4,334** | Distinct non-null `CustomerID` |
| **Mean AOV** | **£518.53** | Pulled up by large wholesale/bulk orders |
| **Median AOV** | **£302.34** | Typical order value |
| **Repeat Customer Rate** | **65.27%** | 2,829 of 4,334 identified customers ordered 2+ times |
| **Unidentified (Guest) Rows** | **25.14%** | 131,427 rows (£1,511,045.04, 14.74% of gross revenue) |

All core figures in `cleaned_retail.csv` were cross-checked against PostgreSQL (`sql/analysis.sql`) and match to the penny.

---

## 2. Data Cleaning Policy & Waterfall

The raw export had several data quality issues—duplicate rows, zero/negative prices, cancellation invoices, and non-product line items like postage and bank fees. Every step below was applied in order and tracked:

| Stage | Rows | Removed | Revenue (£) | Change (£) | Reason |
| --- | ---: | ---: | ---: | ---: | --- |
| **Raw Dataset** | 541,909 | — | £9,747,747.93 | — | Starting UCI Online Retail export |
| **Drop Exact Duplicates** | 536,641 | 5,268 | £9,726,006.95 | -£21,740.98 | Remove identical duplicate entries |
| **Remove `UnitPrice <= 0`** | 534,129 | 2,512 | £9,748,131.07 | +£22,124.12 | Exclude freebies, damaged write-offs, and bad-debt adjustments |
| **Separate Returns (`C`/`A` or `Qty <= 0`)** | 524,877 | 9,252 | £10,631,048.74 | +£882,917.67 | Move cancellations to `returns_retail.csv` (£905,041.79) for return analysis |
| **Exclude Non-Product Codes** | 522,710 | 2,167 | £10,254,958.68 | -£376,090.06 | Remove `POST` (1,126), `DOT` (706), `M` (316), `BANK CHARGES` (12), `PADS` (3), `AMAZONFEE` (2), `S` (2) |
| **Deduplicate Canonicalized Rows** | **522,708** | **2** | **£10,254,406.83** | **-£551.85** | Drop 2 near-duplicates that became identical after standardizing `Description` |

A few deliberate choices worth noting:
- **Keeping guest checkouts in sales data:** `131,427` rows (`£1.51M`, or `14.74%` of gross revenue) are missing a `CustomerID`. Instead of dropping them, I flagged them with `has_customer_id = False` and only filtered `CustomerID IS NOT NULL` for customer-level metrics (RFM, repeat rate, top customers).
- **Standardizing product names:** `4,070` stock codes had `4,223` description variants, so each `StockCode` was mapped to its most common non-null `Description` to keep product groupings clean, followed by a second deduplication pass.

---

## 3. Key Findings

1. **Strong Q4 seasonality peaking in November:** Monthly revenue climbed from a February low of **£508,081.54** (1,093 orders) to a **November 2011** peak of **£1,452,728.98** (2,751 orders, **+31.58%** MoM). September through November accounted for **£3,586,005.28** (**34.97%** of total gross revenue). December 2011 only contains 9 days of data (**£614,699.25** across 816 orders), so it is flagged as a partial month rather than compared directly to November.
2. **A small group of Champions drives most customer revenue:** Out of 4,334 identified customers, **1,315 Champions** (30.34%) generated **£6,379,520.90** (**72.96%** of identified customer revenue), averaging **9.34 orders** and **£4,851.35** per buyer. At the other end, **468 Lost / One-Time** buyers (10.80%) contributed just **1.34%** (£116,751.07).
3. **Heavy reliance on the UK market:** The **United Kingdom** generated **£8,726,055.18** (**85.10%** of gross revenue, 17,901 orders). Outside the UK, the top markets are **Netherlands** (£283,889.34, 2.77%), **EIRE** (£276,090.86, 2.69%), **Germany** (£205,381.15, 2.00%), **France** (£184,679.00, 1.80%), and **Australia** (£138,103.81, 1.35%). Many top international buyers appear to be wholesale accounts—for example, a single Netherlands customer (`14646`) spent **£279,138.02** across 72 orders.
4. **Wholesale orders pull up the average order value:** **Mean AOV (£518.53)** is **71.5%** higher than **Median AOV (£302.34)** because bulk trade orders skew the distribution. Top revenue products include **REGENCY CAKESTAND 3 TIER** (**£174,156.54**, 13,851 units) and **PAPER CRAFT , LITTLE BIRDIE** (**£168,469.60**, 80,995 units), alongside high-volume staples like **JUMBO BAG RED RETROSPOT** (48,371 units, £94,159.81).
5. **Clear B2B weekday and daytime rhythm:** Sales peak on **Thursday** (**£2,133,716.60**, 4,209 orders) and **Tuesday** (**£2,086,292.87**, 3,511 orders), drop on **Sunday** (£798,796.65), and have **zero orders on Saturday**. Ordering concentrates between **10:00 and 15:00**, peaking at **12:00** (£1,413,961.32).

---

## 4. Business Problems Identified

1. **UK Concentration Risk:** With **85.10%** of sales tied to one country, any UK economic downturn or shipping disruption hits the majority of revenue, while nearby European markets remain under-developed (<3% each).
2. **Large Bulk Cancellations & Fee Leakage:** The **8.83%** return rate (**£905,041.79**) is heavily driven by a few massive cancellations—just two products, **PAPER CRAFT , LITTLE BIRDIE** (`23843`, **£168,469.60**) and **MEDIUM CERAMIC TOP STORAGE JAR** (`23166`, **£77,479.64**), make up **27.18%** of all return value—alongside **£235,281.59** in `AMAZON FEE` and **£146,784.46** in `Manual` adjustments.
3. **Churn Risk Among High-Value Buyers:** **267 At-Risk High Value** customers (averaging **£1,562.11** in historical spend) have not ordered in an average of **149.8 days**, putting **£417,083.24** in historical revenue at risk.

---

## 5. Recommendations

| # | Owner | Action | Expected Impact |
| --- | --- | --- | --- |
| **1** | **CRM / Marketing** | Run a win-back campaign with restock incentives and direct account outreach for the **267 At-Risk High Value** buyers (~150 days inactive) and **852 Loyal Customers** (~95 days inactive). | Reactivating **20–25%** of the At-Risk High Value group recovers **~£83,400–£104,300** in annual revenue. |
| **2** | **Operations & Finance** | Add a pre-fulfillment confirmation step (deposit or credit check) for bulk orders over **£10,000** or **5,000 units**, and review `AMAZON FEE` (£235.3K) and `Manual` (£146.8K) adjustments. | Cutting large merchandise cancellations in half saves **~£123,000/year** in return leakage and stabilizes stock planning. |
| **3** | **International Sales** | Grow wholesale accounts in **Netherlands, EIRE, Germany, France, and Australia** (currently £1.09M / 10.61% combined) with localized trade catalogs and volume-tier pricing. | Lifting international share from **14.90%** to **20.0%** adds **~£650,000+** in incremental gross revenue. |

---

## 6. Limitations & Next Steps

- **No cost/margin data:** The dataset has `UnitPrice` and `Quantity` only—no COGS, shipping costs, or ad spend—so all figures reflect **revenue**, not **profit**.
- **25.14% guest checkouts:** `131,427` rows (£1.51M) have no `CustomerID`, which limits customer-level tracking on those orders.
- **Partial final month & 1-year span:** December 2011 stops at Dec 9, and having just over 12 months of data prevents multi-year YoY comparisons.
- **Next steps:** Pull COGS from the ERP to analyze gross margin by SKU, require account IDs on B2B checkouts, and automate monthly RFM tracking in PostgreSQL.
