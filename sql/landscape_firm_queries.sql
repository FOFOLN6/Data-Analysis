-- Landscape architecture firm: customers, contracts and invoices
-- Runs in SQLite (see notebooks/billing_sql_analysis.ipynb)

-- L1. Business overview
SELECT
    (SELECT COUNT(*) FROM customers)                  AS customers,
    (SELECT COUNT(*) FROM contracts)                  AS contracts,
    (SELECT ROUND(SUM(ContractAmt), 0) FROM contracts) AS total_contract_value,
    (SELECT COUNT(*) FROM invoices)                   AS invoices,
    (SELECT ROUND(SUM(InvoiceAmt), 0) FROM invoices)  AS total_invoiced;

-- L2. Contract value by project category
SELECT
    CASE
        WHEN ContractType LIKE '%housing%'
          OR ContractType LIKE '%multifamily%'                     THEN 'Housing developments'
        WHEN ContractType LIKE '%park%'
          OR ContractType LIKE '%playground%'
          OR ContractType LIKE '%school%'
          OR ContractType LIKE '%town%'
          OR ContractType LIKE '%city%'                            THEN 'Parks, schools & public'
        WHEN ContractType LIKE '%residential%'                     THEN 'Residential'
        ELSE 'Commercial & other'
    END                               AS category,
    COUNT(*)                          AS contracts,
    ROUND(SUM(ContractAmt), 0)        AS total_value,
    ROUND(AVG(ContractAmt), 0)        AS avg_value
FROM contracts
GROUP BY category
ORDER BY total_value DESC;

-- L3. Top 5 customers by contract value
SELECT
    c.CustomerID,
    c.City,
    COUNT(k.ContractNum)        AS contracts,
    ROUND(SUM(k.ContractAmt), 0) AS total_value
FROM customers AS c
JOIN contracts AS k ON k.CustomerID = c.CustomerID
GROUP BY c.CustomerID, c.City
ORDER BY total_value DESC
LIMIT 5;

-- L4. Customers with no contracts
SELECT c.CustomerID, c.City
FROM customers AS c
LEFT JOIN contracts AS k ON k.CustomerID = c.CustomerID
WHERE k.ContractNum IS NULL;

-- L5. Billing reconciliation: invoiced amount vs contract amount
SELECT
    k.ContractNum,
    k.ContractType,
    k.ContractAmt                          AS contract_amount,
    SUM(i.InvoiceAmt)                      AS total_invoiced,
    SUM(i.InvoiceAmt) - k.ContractAmt      AS difference
FROM contracts AS k
JOIN invoices  AS i ON i.ContractNum = k.ContractNum
GROUP BY k.ContractNum, k.ContractType, k.ContractAmt
HAVING SUM(i.InvoiceAmt) <> k.ContractAmt
ORDER BY ABS(SUM(i.InvoiceAmt) - k.ContractAmt) DESC;

-- L6. Accounts receivable aging at 2023-12-31
WITH open_invoices AS (
    SELECT
        InvoiceNum,
        InvoiceAmt,
        julianday('2023-12-31') - julianday(InvoiceDate) AS days_outstanding
    FROM invoices
    WHERE InvoicePaid = 0
      AND InvoiceDate <= '2023-12-31'
)
SELECT
    CASE
        WHEN days_outstanding <= 30 THEN '1) 0-30 days'
        WHEN days_outstanding <= 60 THEN '2) 31-60 days'
        WHEN days_outstanding <= 90 THEN '3) 61-90 days'
        ELSE                             '4) Over 90 days'
    END                          AS aging_bucket,
    COUNT(*)                     AS invoices,
    ROUND(SUM(InvoiceAmt), 0)    AS amount_due
FROM open_invoices
GROUP BY aging_bucket
ORDER BY aging_bucket;

-- L7. Scheduled future billing (invoices dated after 2023)
SELECT
    strftime('%Y', InvoiceDate) AS year,
    COUNT(*)                    AS invoices,
    ROUND(SUM(InvoiceAmt), 0)   AS amount
FROM invoices
WHERE InvoiceDate > '2023-12-31'
GROUP BY year
ORDER BY year;

-- L8. Lead time: days from signing to project start
SELECT
    ROUND(AVG(julianday(StartDate) - julianday(SigningDate)), 0) AS avg_days,
    MIN(julianday(StartDate) - julianday(SigningDate))           AS min_days,
    MAX(julianday(StartDate) - julianday(SigningDate))           AS max_days,
    SUM(CASE WHEN julianday(StartDate) - julianday(SigningDate) > 90 THEN 1 ELSE 0 END) AS contracts_over_90_days
FROM contracts;
