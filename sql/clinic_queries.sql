-- Medical clinic: patients, visits and billing
-- Runs in SQLite (see notebooks/billing_sql_analysis.ipynb)

-- C1. Revenue by service
SELECT
    it.InvoiceItem               AS service,
    COUNT(*)                     AS times_billed,
    ROUND(SUM(b.InvoiceAmt), 0)  AS revenue
FROM billing AS b
JOIN invoice_items AS it ON it.InvoiceItemID = b.InvoiceItemID
GROUP BY it.InvoiceItem
ORDER BY revenue DESC
LIMIT 8;

-- C2. Collections: paid vs unpaid and insurance coverage
SELECT
    CASE WHEN InvoicePaid = 1 THEN 'Paid' ELSE 'Unpaid' END     AS status,
    COUNT(*)                                                    AS invoices,
    ROUND(SUM(InvoiceAmt), 0)                                   AS amount,
    ROUND(100.0 * SUM(InvoiceAmt) / (SELECT SUM(InvoiceAmt) FROM billing), 1) AS pct_of_billing,
    SUM(CASE WHEN Insurance > 0 THEN 1 ELSE 0 END)              AS with_insurance_payment
FROM billing
GROUP BY status;

-- C3. Walk-in vs scheduled visits
WITH visit_bill AS (
    SELECT v.VisitID, v.WalkIn, SUM(b.InvoiceAmt) AS bill
    FROM visits AS v
    LEFT JOIN billing AS b ON b.VisitID = v.VisitID
    GROUP BY v.VisitID, v.WalkIn
)
SELECT
    CASE WHEN WalkIn = 1 THEN 'Walk-in' ELSE 'Scheduled' END AS visit_type,
    COUNT(*)              AS visits,
    ROUND(AVG(bill), 2)   AS avg_bill_per_visit
FROM visit_bill
GROUP BY visit_type;

-- C4. Data quality: the same visit reason typed in different ways
SELECT
    LOWER(TRIM(Reason))             AS standardized_reason,
    COUNT(DISTINCT Reason)          AS spellings,
    GROUP_CONCAT(DISTINCT '"' || Reason || '"') AS versions_found
FROM visits
GROUP BY LOWER(TRIM(Reason))
HAVING COUNT(DISTINCT Reason) > 1;
