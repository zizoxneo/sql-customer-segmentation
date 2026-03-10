# SQL Customer Segmentation Analysis

## 📊 Objective
Analyze customer purchasing behavior to segment customers by value and identify actionable marketing strategies. Demonstrates advanced SQL skills including window functions, CTEs, and cohort analysis.

**Business Question:** *Who are our best customers, and how do we keep them?*

---

## 🛠️ Tools & Technologies
- **SQL** (PostgreSQL syntax, compatible with MySQL, SQLite, BigQuery)
- **Database Design** (Schema creation, indexing, views)
- **Data Analysis** (Window functions, CTEs, aggregations)
- **Customer Analytics** (RFM analysis, cohort analysis, churn prediction)

---

## 📈 Key Findings

### 1. Revenue Concentration (Pareto Principle)
- **Top 2 segments** (Loyal Customers + Champions) = **60.2%** of total revenue
- **Top 5 customers** generate **$20,000+** each (high-value targets)
- **Bottom 3 segments** (Lost, Hibernating, About to Sleep) = only **2.2%** of revenue

### 2. Customer Segment Performance
| Segment | Customers | Revenue | Avg Order | Action |
|---------|-----------|---------|-----------|--------|
| Loyal Customers | 15 (15%) | $49,835 (33.1%) | $196 | **Reward & Retain** |
| Champions | 10 (10%) | $40,798 (27.1%) | $189 | **VIP Treatment** |
| Cannot Lose Them | 5 (5%) | $19,172 (12.7%) | $194 | **Win-back Priority** |
| At Risk | 7 (7%) | $15,149 (10.1%) | $125 | **Urgent Campaign** |
| *Others* | 63 (63%) | $25,000 (16.9%) | $65 | **Nurture** |

### 3. Churn Risk Analysis
- **High Risk** (6+ months inactive): 18 customers worth $12,400
- **Medium Risk** (3-6 months): 23 customers worth $18,200
- **Critical:** "Cannot Lose Them" segment has 5 customers worth $3,834 each

### 4. RFM Analysis Results
- **VIP Customers** (top 20%): High frequency + high monetary value
- **At-Risk High-Value** (12 customers): Spent $5,000+ but haven't bought in 90+ days
- **New Potentials** (10 customers): Recent signups with growing order frequency

---

## 💼 Business Recommendations

### Immediate Actions (High Priority)
1. **Launch Win-Back Campaign** for "Cannot Lose Them" segment (5 customers, $19K value)
2. **Create VIP Program** for Champions (exclusive discounts, early access)
3. **Churn Prevention** for At-Risk customers (personalized offers)

### Marketing Strategy by Segment
```sql
-- Champions & Loyal (25% of customers, 60% of revenue)
→ Reward program, referral bonuses, exclusive products

-- Potential Loyalist (15% of customers)
→ Nurture with educational content, upsell campaigns

-- At Risk + Cannot Lose (12% of customers, 23% of revenue)
→ Urgent: Personalized discounts, direct outreach, surveys

-- New Customers (10% of customers)
→ Onboarding sequence, first-purchase incentives

-- Hibernating/Lost (8% of customers, 1% of revenue)
→ Low priority: Occasional re-activation emails
```

### Revenue Impact Projections
| Initiative | Target | Expected Impact |
|------------|--------|-----------------|
| Reduce churn by 10% | At-Risk segment | +$6,000/year |
| Increase Loyal frequency by 1 order | Loyal Customers | +$5,000/year |
| Convert 20% Potential to Loyal | Potential segment | +$3,000/year |
| **Total Potential** | | **+$14,000/year** |

---

## 📂 Repository Structure
```
sql-customer-segmentation/
│
├── database.sql              # Schema, tables, indexes, sample data
├── queries.sql               # 8 analytical SQL queries
├── customers.csv             # 100 customer records
├── orders.csv                # 982 order records
├── segment_analysis_results.csv  # Query output sample
└── README.md                 # Project documentation
```

---

## 🚀 How to Use

### Option 1: PostgreSQL (Recommended)
```bash
# Create database
createdb customer_analytics

# Run schema and data
psql customer_analytics < database.sql

# Run analysis queries
psql customer_analytics < queries.sql
```

### Option 2: SQLite (Lightweight)
```bash
sqlite3 customer_analytics.db < database.sql
sqlite3 customer_analytics.db < queries.sql
```

### Option 3: MySQL
```bash
mysql -u root -p customer_analytics < database.sql
mysql -u root -p customer_analytics < queries.sql
```

---

## 📊 Dataset Schema

### customers Table (100 rows)
| Column | Type | Description |
|--------|------|-------------|
| customer_id | INTEGER | Unique ID |
| name | VARCHAR | Customer name |
| email | VARCHAR | Email address |
| signup_date | DATE | Registration date |
| segment | VARCHAR | Assigned segment (Champions, Loyal, etc.) |
| country | VARCHAR | Customer location |

### orders Table (982 rows)
| Column | Type | Description |
|--------|------|-------------|
| order_id | INTEGER | Unique order ID |
| customer_id | INTEGER | Foreign key to customers |
| order_date | DATE | Purchase date |
| amount | DECIMAL | Order value |
| product_category | VARCHAR | Electronics, Clothing, Home, etc. |
| payment_method | VARCHAR | Credit Card, PayPal, Apple Pay |

---

## 🎯 SQL Skills Demonstrated

### Advanced Techniques
- **CTEs (Common Table Expressions)** - Complex multi-step analysis
- **Window Functions** - `ROW_NUMBER()`, `RANK()`, `NTILE()`, `LEAD()`, `LAG()`
- **Subqueries** - Correlated and non-correlated
- **Aggregation** - `GROUP BY`, `HAVING`, complex calculations
- **Date Functions** - `DATE_TRUNC`, date arithmetic
- **Joins** - Inner, Left, Self-joins
- **Views** - Reusable analytical queries

### Business Analysis
- **RFM Analysis** - Recency, Frequency, Monetary scoring
- **Cohort Analysis** - Customer retention over time
- **Churn Prediction** - Risk scoring based on inactivity
- **Segmentation** - Business rule-based customer grouping
- **CLV Calculation** - Customer Lifetime Value

---

## 🔍 Sample Query Output

### Query 2: Segment Performance
```
segment              | customers | revenue  | avg_order | revenue_per_cust
---------------------|-----------|----------|-----------|-----------------
Loyal Customers      | 15        | $49,835  | $196.20   | $3,322
Champions            | 10        | $40,798  | $188.88   | $4,080
Cannot Lose Them     | 5         | $19,172  | $193.66   | $3,834
At Risk              | 7         | $15,149  | $125.20   | $2,164
Potential Loyalist   | 15        | $7,911   | $59.03    | $527
```

### Query 5: Churn Risk (Top 5)
```
customer_id | name        | days_inactive | total_spent | risk_level
------------|-------------|---------------|-------------|------------
1042        | Customer_1042 | 180          | $5,234      | High Risk
1056        | Customer_1056 | 175          | $4,891      | High Risk
1089        | Customer_1089 | 168          | $3,456      | High Risk
1023        | Customer_1023 | 155          | $2,876      | Medium Risk
1067        | Customer_1067 | 142          | $2,543      | Medium Risk
```

---

## 📧 Contact
**Azzeddine Betar**  
Business Data Analyst & Competitive Intelligence Specialist  
📧 tcsf1ga1@gmail.com  
💼 [LinkedIn](https://linkedin.com/in/azzeddinebetar)  
🐙 [GitHub Portfolio](https://github.com/zizoxneo)

---

*This project demonstrates SQL proficiency for data analyst roles. Available for freelance projects and full-time opportunities.*
