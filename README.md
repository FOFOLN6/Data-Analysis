# Customer & Billing Analysis with SQL

Two small business databases, originally built in **Microsoft Access**, analysed with **SQL** to answer the questions a finance or operations team would ask:

- Where does revenue come from, and who are the biggest customers?
- Does what we billed match what the client agreed to?
- How much money is still owed, and for how long?

| Database | Tables | Rows |
|---|---|---|
| Landscape architecture firm | customers, contracts, invoices | 41 · 66 · 172 |
| Medical clinic | patients, visits, billing, invoice items | 51 · 87 · 206 · 20 |

---

## Key Findings

**1. Billing errors on three contracts.** A reconciliation query comparing invoices with contract amounts found one contract **over-invoiced by $11,000**, another by $500, and one **under-billed by $1,000**.

| Contract | Agreed | Invoiced | Difference |
|---|---|---|---|
| 3072 – affordable housing site | $46,000 | $57,000 | **+$11,000** |
| 3104 – residential front walk | $6,500 | $5,500 | **−$1,000** |
| 3034 – neighbourhood park | $8,500 | $9,000 | **+$500** |

**2. $211,250 was unpaid at year-end 2023, and 40% of it was over 90 days old.**

![Receivables aging](images/receivables_aging.png)

**3. Housing developments are 61% of contract value** ($1.07M of $1.76M) from only 16 of 66 contracts, while residential jobs are the most common (22) but the smallest ($4,658 on average).

![Contract value by category](images/contract_value_by_category.png)

**4. The clinic has collected only 58% of what it billed**, and "Office visit" is its largest revenue line.

**5. Data quality:** the same visit reason was typed two ways (`"Influenza"` and `"Influenza "` with a trailing space), which would split it in any report. Two customers have no contracts at all.

---

## SQL Techniques Used

| Technique | Used for |
|---|---|
| `JOIN`, `LEFT JOIN … IS NULL` | linking customers, contracts and invoices; finding customers with no contracts |
| `GROUP BY` + `HAVING` | billing reconciliation (only contracts where totals don't match) |
| `CASE WHEN` | grouping contract types into categories; aging buckets |
| CTEs (`WITH`) | receivables aging, bill per visit |
| Subqueries | overview totals, % of billing |
| Date functions (`julianday`, `strftime`) | days outstanding, lead time, billing by year |
| `LOWER(TRIM())`, `GROUP_CONCAT` | detecting inconsistent text entries |

## Project Structure

```
├── sql/
│   ├── landscape_firm_queries.sql    8 queries: revenue, customers, reconciliation, aging
│   └── clinic_queries.sql            4 queries: services, collections, visits, data quality
├── notebooks/
│   └── billing_sql_analysis.ipynb    Runs every query with results and charts
├── data/                              Tables exported from Access (personal details removed)
│   ├── landscape_firm/
│   └── clinic/
├── access-databases/                  Original Access databases (tables, queries, forms, reports)
├── excel-and-power-bi/                Related Excel and Power BI dashboards
└── images/
```

## How to Run

```bash
pip install pandas matplotlib jupyter
jupyter notebook notebooks/billing_sql_analysis.ipynb
```

The notebook loads the CSV files into an in-memory SQLite database, so no database server is needed. The `.sql` files can also be run in any SQLite tool (for example DB Browser for SQLite).

## Tools

SQL (SQLite) · Microsoft Access · Python (pandas, Matplotlib) · Excel · Power BI

## Author

**Liora Lin**
[LinkedIn](https://www.linkedin.com/in/fangfang99) · [GitHub](https://github.com/FOFOLN6)
