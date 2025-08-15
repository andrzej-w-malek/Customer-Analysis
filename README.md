# Sales Analysis

## Overview
**Purpose:**  
A concise, reproducible report that quantifies customer revenue concentration (by LTV), cohort revenue behaviour (with first-day focus), and cohort churn — and turns those findings into prioritized, actionable recommendations.

**Quick snapshot**
- **Top 25%** of customers → **~65.7%** of revenue  
- **Bottom 25%** → **~2.1%** of revenue  
- **First day** (day 0) of customer life → **~62%** of revenue contribution  
- **Average first-day spend**: dropped from **2,626 (2021)** to **1,878 (2024)**  
- **Churn**: ~**9%** (cohort average, subject to churn definition below)

**Definitions & assumptions**  
- **LTV (here):** historical lifetime revenue per customer (sum of their orders up to analysis date).
- **Cohort:** customers grouped by **year of first purchase**. Consider monthly cohorts for higher resolution.  
- **First-day revenue:** revenue generated on the calendar day of the customer's first purchase. This reduces long-tail time-cumulation bias.  
- **Churn definition used in SQL:** customers with **no purchases in the last 6 months**.  

---

## Business Problems

1. **Contribution by LTV** - How much do clients contribute to overall revenue based on their lifetime value (LTV)?  
2. **Cohort Analysis** - How much do clients contribute to overall revenue based on their cohort?  
3. **Churn Rate** - What is the churn rate of clients based on their cohort?

*(These three questions drive the analyses below and the recommended next steps.)*

---

## Analysis

### 1. LTV Contribution

**Goal:** quantify how revenue is distributed across customer LTV buckets and identify where to prioritise retention/expansion efforts.

**Approach**
- Compute historical LTV per customer.  
- Bucket customers into groups (bottom 25%, 25-75%, top 25%) — consider finer resolution.  
- Compute revenue share and customer count per bucket.

**Query:** [1_income_per_ltv_class.sql](Scripts/1_income_per_ltv_class.sql)

**Visual:** ![ltv_pie](Images/income_per_ltv_class.png)

**Key Findings:**
- The bottom 25 percent of clients contribute only **2.1%** to overall revenue.  
- The top 25 percent contribute **65.7%** of overall revenue — revenue is highly concentrated.

**Business Insights:**
- **Prioritise the top 25%**: retention, tailored offers, dedicated account outreach, and loyalty tiers will protect the majority of revenue.  
- **Monetize smartly across segments:** introduce personalized upsells and cross-sells for mid-tier clients to move them up the distribution.

---

### 2. Cohort Analysis

**Goal:** measure how cohorts (by first purchase year) contribute revenue over time and detect changes in early monetization.

**Approach**
- Build cohorts.  
- For each cohort, compute revenue contribution by `days_since_first_purchase`.  
- Focus analysis on **day 0** (first calendar day) to avoid cumulative bias.

**Query:** [2_cohort_analysis.sql](Scripts/2_cohort_analysis.sql)

**Visuals:**  
- ![days_since_purchase](Images/cohort_revenue_contribution.png)  
- ![cohort_0_day](Images/cohort_year_customer_revenue.png)

**Interpretation of visuals**
- The first day of purchase accounts for **~62%** of the cohort’s total contribution.  
- The cumulative contribution over the first 31 days is **~62.7%**, indicating a heavy front-loaded revenue pattern.
- **Average first-day spend** by cohort year shows a decline from 2021 → 2024 (2,626 → 1,878), while total revenue grew — interpreted as more low-spend customers being acquired.

**Key Findings:**
- Early monetization (day 0) is critical for revenue.  
- Recent cohorts (2021–2024) show **declining average first-day spend**, suggesting dilution in customer quality or a change in product/offer mix.

**Business Insights:**
- **Optimize the first purchase experience:** targeted onboarding, day-0 upsells, personalized first-purchase bundles, and explicit value-communication.  
- **Acquisition channel audit:** correlate cohort quality with acquisition source — pause or optimize channels driving low first-day spend.  
- **Experimentation:** design A/B tests for first-purchase incentives (different discount structures, bundling vs. single item discounts) and measure impact on both first-day revenue and subsequent retention.

---

### 3. Churn Rate

**Goal:** measure churn (inactive customers) per cohort, detect trends, and estimate retention risk.

**Approach**
- Define churn as customers with no purchases in the last **6 months**.  
- For each cohort, compute number churned vs active and churn rate = `churned / cohort_size`.

**Query:** [3_churned_client_analysis.sql](Scripts/3_churned_client_analysis.sql)

**Visual:** ![churn](Images/churned_vs_active_by_cohort.png)

**Key Findings:**
- Churn rate is approximately **9%** across cohorts (using the 180-day inactivity rule).

**Business Insights:**
- A **stable ~9% churn** suggests retention is steady but still meaningful.  
- Prioritise retention experiments targeted at cohorts with both high churn and high LTV.
- Consider different (e.g., 90 days) for product categories with faster buying cycles — churn sensitivity matters.

**Actionable retention ideas**
- Automated re-engagement campaigns around day 30–60.  
- Win-back flow for churned customers with tailored offers based on first purchase behavior.

---

## Conclusion and Suggestions

**Conclusions (concise)**  
- Revenue is highly concentrated in the top quartile; protecting and growing this segment delivers outsized ROI.  
- The first purchase day is mission-critical — improvements here ripple strongly through total revenue.  
- Recent cohorts show dilution of first-day spend — investigate acquisition mix and product/price changes.  
- Churn is stable but should be measured against revenue impact, not just percent.

---

## Tools used
- **Database:** PostgreSQL  
- **Data Analysis:** PostgreSQL, DBeaver
- **Data Visualization:** Matplotlib (plots), images embedded in `Images/`  
- **Drafting / insights:** ChatGPT (report structuring and  visualization recommendations)

---

### Mini appendix — useful formulas & SQL notes
- **Historical LTV (per customer)** = `SUM(order_amount) FILTER (WHERE order_status = 'completed')`  
- **Revenue share (group)** = `100 * SUM(group_revenue) / SUM(total_revenue)`  
- **Churn rate (cohort)** = `COUNT(churned_customers) * 1.0 / COUNT(total_customers_in_cohort)`  
- **Recommended churn parameter:** make `churn_window_days` a query parameter (default = 180).

---

**If you want:** paste this as the README.md (it’s ready), or I can also:
- produce `scripts/plot_results.py` to regenerate the PNGs from CSVs, or  
- create a short reproducible `Makefile` with `make run-sql` and `make plot`.

