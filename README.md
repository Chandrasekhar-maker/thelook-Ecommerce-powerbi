# TheLook E-Commerce — End-to-End Power BI & SQL Analytics

An end-to-end Business Intelligence and data analytics project built on **TheLook E-Commerce** dataset—a large-scale, multi-table synthetic e-commerce dataset originally created for big-data analytics (Google BigQuery). This project takes raw transactional data through **PostgreSQL** cleaning and modeling into a **Star Schema** semantic model and a 3-page interactive **Power BI (`.pbip`)** executive dashboard.

---

## Project Overview

| Component | Details |
| :--- | :--- |
| **Dataset** | TheLook E-Commerce (Big-Data Scale Relational Dataset) |
| **Database & ETL** | PostgreSQL (`order_items`, `products`, `users` → SQL Views) |
| **BI Tool & Format** | Power BI Desktop (`.pbip` / TMDL / PBIR source-controlled format) |
| **Data Model** | Star Schema (`clean_order_items` fact + 3 dimension tables) |
| **Dashboard Pages** | Sales Overview, Customers, Products |

---

## Working with a Big-Data Dataset

**TheLook E-Commerce** simulates a real-world, high-volume online retail platform with hundreds of thousands of line-item transactions across orders, products, users, and fulfillment timestamps. Working with a dataset at this scale required deliberate engineering choices rather than loading raw CSVs directly into visuals:

1. **Database-First Preprocessing (PostgreSQL)**: Instead of performing heavy row-by-row transformations inside Power Query, raw tables (`order_items`, `products`, `users`) were loaded into PostgreSQL and transformed into lightweight, cleaned SQL views (`clean_order_items`, `clean_products`, `clean_users`).
2. **Column Pruning & Type Optimization**: Only analytics-relevant columns were exposed to Power BI, and text timestamps were cast to native `date` types in SQL to reduce memory footprint in Power BI's VertiPaq engine.
3. **Star Schema Modeling**: Separating transactional facts from descriptive product, user, and date attributes ensures fast filter propagation and scalable DAX aggregations.

---

## Data Pipeline & Architecture

### 1. SQL Data Cleaning & Feature Engineering ([`cleaning.sql`](cleaning.sql))
Raw tables were cleaned and standardized using PostgreSQL views:
- **`clean_order_items`**: Safely parsed `created_at`, `shipped_at`, and `delivered_at` text fields into `date` types using `LEFT(NULLIF(..., ''), 10)::date` while preserving `order_id`, `user_id`, `product_id`, `status`, and `sale_price`.
- **`clean_products`**: Trimmed whitespace and standardized missing `name` and `brand` values to `'Unknown'` using `COALESCE(NULLIF(TRIM(...), ''), 'Unknown')`.
- **`clean_users`**: Extracted `signup_date` and engineered an `age_group` dimension (`Under 25`, `25-34`, `35-44`, `45-54`, `55+`, `Unknown`) using `CASE WHEN` logic.

### 2. Star Schema Data Model
Power BI connects to PostgreSQL (`theLook_ecommerce`) in **Import** mode and organizes the data into a clean **Star Schema**:
- **Fact Table**: `clean_order_items`
- **Dimension Tables**:
  - `clean_products` (`1 : *` on `id` → `product_id`)
  - `clean_users` (`1 : *` on `id` → `user_id`)
  - `Date` (DAX calculated calendar table spanning `MIN(order_date)` to `MAX(order_date)`, `1 : *` on `Date` → `order_date`)

![Data Model Star Schema](images/model.png)

### 3. DAX Measures & Business Logic
Key KPIs were authored in DAX inside `clean_order_items`:
- **Revenue & Orders**: `Revenue` and `total orders` explicitly exclude `"Returned"` and `"cancelled"` items to reflect net realized sales.
- **Cost & Profitability**: `total cost` iterates line items via `SUMX` + `RELATED(clean_products[cost])`, feeding `profit` (`[Revenue] - [total cost]`) and `profit margin` (`DIVIDE([profit], [Revenue])`).
- **Time Intelligence**: `Revenue Last Month` (`DATEADD('Date'[Date], -1, MONTH)`) and `MoM Growth %` track month-over-month momentum.
- **Returns & Customer Value**: `Returned items`, `Return Rate` (returned items over completed + returned), `Total Customers`, `Avg Order Value`, and `Revenue per Customer`.

---

## Dashboard Visuals

### 1. Sales Overview
Tracks top-line KPIs (`total orders`, `Revenue`, `profit`, `profit margin`), **Month-over-Month Growth %**, monthly revenue trend, revenue by product category, and geographic revenue distribution with interactive **Year** filtering (`2019–2022`).

![Sales Overview Dashboard](images/Sales.png)

### 2. Customer & Traffic Source Analysis
Analyzes customer acquisition and monetization across **age groups**, **gender** (donut split), **traffic sources** (`Search`, `Organic`, `Facebook`, `Email`, `Display`), and **country** (waterfall contribution), alongside `Total Customers` and `Revenue per Customer` KPIs.

![Customers Dashboard](images/Users.png)

### 3. Product & Return Rate Analysis
Evaluates category-level profitability and operational efficiency with a **Return Rate by Category** bar chart and a conditionally formatted **Category-wise Analysis** table (`profit`, `Revenue`, `profit margin`, `Return Rate`, `Returned items`).

![Products Dashboard](images/products.png)

---

## Skills Learned

- **Big-Data & Relational Analytics**: Structuring and querying large multi-table e-commerce datasets (`order_items`, `products`, `users`) without degrading BI report performance.
- **SQL Data Cleaning & Feature Engineering**: Writing PostgreSQL views with `NULLIF`, `COALESCE`, `TRIM`, safe `date` casting, and `CASE` segmentation.
- **Data Modeling (Star Schema)**: Designing 1-to-many relationships, separating fact and dimension tables, and building a dynamic DAX `Date` table.
- **DAX & Time Intelligence**: Mastering `CALCULATE` filter modifiers, `SUMX`/`RELATED` row-context calculations, safe division with `DIVIDE`, and `DATEADD` period comparisons.
- **Power BI UI/UX & Storytelling**: Designing a cohesive dark-themed executive dashboard with KPI cards, waterfall/donut/trend charts, slicers, and conditional formatting.
- **Modern BI Version Control**: Managing Power BI Projects (`.pbip`, TMDL, PBIR) with Git and GitHub while excluding local cache/settings via `.gitignore`.

---

## Repository Structure

```text
thelook-ecommerce/
├── cleaning.sql                               # PostgreSQL table schemas & cleaned views
├── thelook-ecommerce_dashboard.pbip           # Power BI Project entry file
├── thelook-ecommerce_dashboard.Report/        # PBIR report definition & page visuals
├── thelook-ecommerce_dashboard.SemanticModel/ # TMDL tables, relationships & DAX measures
├── images/                                    # Dashboard & data model screenshots
│   ├── Sales.png
│   ├── Users.png
│   ├── products.png
│   └── model.png
└── .gitignore                                 # Excludes .pbi/cache.abf & localSettings.json
```

---

## How to Run Locally

1. Load the **TheLook E-Commerce** dataset into a local **PostgreSQL** database named `theLook_ecommerce`.
2. Execute [`cleaning.sql`](cleaning.sql) to create the `clean_order_items`, `clean_products`, and `clean_users` views.
3. Open [`thelook-ecommerce_dashboard.pbip`](thelook-ecommerce_dashboard.pbip) in **Power BI Desktop** and refresh the data connection to `localhost:5432`.
