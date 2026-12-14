# Electronic Product Warranty & Repair Management System

A MySQL 8.0+ relational database project for managing electronic product purchases, warranty coverage, diagnostic inspections, repair jobs, spare-part usage and supplier inventory.

**Module:** CMP7214 Advanced Databases  
**Project authors (as listed in the report):** Ravindra Tanniru and Ndidi Isaac Koseku

## Project overview

The database centralises post-sale operations and supports traceability from a customer purchase and product serial number through warranty coverage, inspection, repair execution and spare-part consumption.

The implementation contains **13 relational tables**: 12 core domain entities plus the `Repair_Part` associative table, which resolves the many-to-many relationship between repairs and spare parts.

### Database areas

- **Retail sales:** `Customer`, `Retailer`, `Purchase`
- **Product and coverage:** `Manufacturer`, `Product`, `Warranty`
- **Workshop operations:** `Service_Centre`, `Technician`, `Inspection`, `Repair`
- **Parts and suppliers:** `Supplier`, `Spare_Part`, `Repair_Part`

## Repository structure

```text
.
├── README.md
├── LICENSE
├── .gitignore
├── docs/
│   └── Advanced_Database_Report.pdf
├── notebooks/
│   └── Electronic_Product_Warranty_Repair_Management.ipynb
└── sql/
    ├── 01_schema_and_sample_data.sql
    └── 02_analytical_queries_and_index.sql
```

## Requirements

- MySQL Server 8.0 or later
- MySQL Workbench or another MySQL client
- Google account to open and run the notebook in Google Colab
- Python packages used in the notebook: `mysql-connector-python`, `pandas`, `sqlalchemy`

## Run the database locally

1. Open MySQL Workbench and connect to your MySQL 8.0+ server.
2. Open and execute `sql/01_schema_and_sample_data.sql`. **This script drops and recreates** `electronics_warranty_system`, so do not run it against a database containing data you need.
3. Open and execute `sql/02_analytical_queries_and_index.sql`.
4. Review the query outputs and compare the `EXPLAIN` plans before and after index creation.

## Run with Google Colab

1. Upload this repository to your GitHub account (or download the ZIP and upload it).
2. Open `notebooks/Electronic_Product_Warranty_Repair_Management.ipynb` in Google Colab.
3. Provision or use a MySQL 8.0+ server that is reachable from Colab. Colab itself does not provide a persistent MySQL server.
4. In Colab, add the connection values as Colab Secrets named `MYSQL_HOST`, `MYSQL_PORT`, `MYSQL_USER`, `MYSQL_PASSWORD`, and `MYSQL_DATABASE`. Enable notebook access to those secrets.
5. Run the notebook cells in order. It creates the schema and sample records, executes the three analytical queries, and displays query results with pandas.

**Security:** Never commit database passwords, access tokens or other credentials to GitHub. Use Colab Secrets or environment variables. Avoid exposing a MySQL server publicly; use a trusted host and restrict inbound access.

## Analytical SQL demonstrated

1. **Manufacturer repair-cost classification:** multi-table joins, `CASE`, `COALESCE`, aggregation, `GROUP BY` and `HAVING`.
2. **High-cost repair traceability:** joins across the sales, product, diagnostic and repair lifecycle, plus a nested aggregate subquery in `HAVING`.
3. **Technician workload and stock alerts:** a CTE, `RANK()` window function and supplier joins, filtering parts with `StockQty < 15`.
4. **Query optimisation:** composite B-Tree index `idx_repair_status_date` on `(RepairStatus, RepairDate)`, assessed using `EXPLAIN`.

## Important implementation notes

- Warranty date validity is constrained by `EndDate > StartDate`.
- Repair status is limited to `Pending`, `In Progress`, `Completed` or `Cancelled`.
- Repair warranty coverage is optional (`WarrantyID` may be `NULL` for a paid/out-of-warranty repair).
- `Repair_Part` uses `(RepairID, PartID)` as a composite primary key and stores `QuantityUsed`.
- Stock quantity and part cost have non-negative/positive checks as defined in the schema.

## Report

The supplied academic report is included under `docs/`. It contains the Chen ER diagram, entity and relationship descriptions, table implementation, query explanations, screenshots and references. See the report for the authors' original discussion and assessment context.

## Google Colab launch

After pushing this repository to GitHub, open the notebook in Colab using:

`https://colab.research.google.com/github/icekidfury/electronic-product-warranty-repair-management/blob/main/notebooks/Electronic_Product_Warranty_Repair_Management.ipynb`

This link is configured for the GitHub account and repository selected for this project.
