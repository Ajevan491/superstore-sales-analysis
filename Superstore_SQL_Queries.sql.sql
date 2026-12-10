============================================================================
SECTION 4: DATA ANALYSIS USING SQL | SUPERSTORE SALES PROJECT
============================================================================


============================================================================
4.1 SQL SETUP AND DATA VALIDATION
============================================================================
--Business question: Was the dataset imported completely and correctly?
--This query checks row count, revenue, unique orders and unique customers.
--COUNT(*) counts all rows, including rows with blanks in some columns.
--SUM(Sales) adds up all recorded sales values.
--ROUND(number, 2) displays a number rounded to two decimal places.
--COUNT(DISTINCT ...) counts unique non-NULL IDs rather than every row.
--Compare these results with the figures from the Excel analysis.
--Evidence: SQL_01_Data_Validation.png
SELECT
    COUNT(*) AS total_records,                     -- Total number of sales rows.
    ROUND(SUM(Sales), 2) AS total_revenue,         -- Total recorded revenue.
    COUNT(DISTINCT "Order ID") AS unique_orders,  -- Number of different orders.
    COUNT(DISTINCT "Customer ID") AS unique_customers -- Different customers.
FROM superstore;                                  -- Read the entire dataset.


============================================================================
4.2 PRODUCT CATEGORY PERFORMANCE
============================================================================
--Business question: Which product category generates the most revenue?
--Each row in the result represents one category, not one transaction.
--COUNT(*) counts sales rows within each category.
--AVG(Sales) is the average Sales value per ROW, not per order.
--Revenue share = category revenue / all-category revenue * 100.
--The smaller SELECT inside brackets is a subquery: it calculates total revenue for the whole table, regardless of category.
--100.0 ensures the percentage calculation uses decimal arithmetic.
--GROUP BY combines rows with the same Category for aggregation.
--ORDER BY ... DESC places the largest total revenue first.
--Evidence: SQL_02_Category_Analysis.png
SELECT
    Category,                                      -- Category name.
    COUNT(*) AS sales_records,                    -- Number of rows in category.
    ROUND(SUM(Sales), 2) AS total_revenue,         -- Category revenue total.
    ROUND(AVG(Sales), 2) AS average_revenue_per_record, -- Mean per row.
    ROUND(
        100.0 * SUM(Sales) /                     -- Revenue for this category...
        (SELECT SUM(Sales) FROM superstore),      -- ...divided by all revenue.
        2                                         -- Round percentage to 2 dp.
    ) AS revenue_share_percent                    -- Name the percentage result.
FROM superstore                                   -- Use the imported sales table.
GROUP BY Category                                 -- One result row per category.
ORDER BY total_revenue DESC;                      -- Highest revenue first.


============================================================================
4.3 REGIONAL SALES PERFORMANCE
============================================================================
--Business question: Which region earns the most revenue, and which has the highest average Sales value per record?
--Compare totals and averages separately: they measure different things.
--AVG(Sales) is NOT the average value of a complete customer order.
--Evidence: SQL_03_Regional_Analysis.png
SELECT
    Region,                                        --Geographic region.
    COUNT(*) AS sales_records,                     -- Number of rows per region.
    ROUND(SUM(Sales), 2) AS total_revenue,          -- Sum of regional sales.
    ROUND(AVG(Sales), 2) AS average_revenue_per_record -- Mean per row.
FROM superstore                                    -- Read sales records.
GROUP BY Region                                    -- Combine rows by region.
ORDER BY total_revenue DESC;                       -- Rank regions by revenue.


============================================================================
4.4 CUSTOMER SEGMENT ANALYSIS AND AVERAGE ORDER VALUE
============================================================================
--Business question: Which segment generates the most revenue, and which segment has the highest average revenue per unique order?
--COUNT(DISTINCT "Order ID") avoids counting the same order multiple times when an order includes several product rows.
--Average order value = segment revenue / number of distinct orders.
--This calculation assumes an Order ID belongs to one segment.
--Evidence: SQL_04_Customer_Analysis.png
SELECT
    Segment,                                       -- Consumer/Corporate/Home Office.
    COUNT(DISTINCT "Order ID") AS unique_orders,   -- Count each order once.
    ROUND(SUM(Sales), 2) AS total_revenue,          -- Revenue for this segment.
    ROUND(
        SUM(Sales) /                             -- Segment's total revenue...
        COUNT(DISTINCT "Order ID"),              -- ...per distinct order.
        2                                          -- Round monetary value to 2 dp.
    ) AS average_order_value                       -- Name the calculated result.
FROM superstore                                    -- Read the sales table.
GROUP BY Segment                                   -- One result per segment.
ORDER BY total_revenue DESC;                       -- Highest total revenue first.


============================================================================
 4.5 HIGHEST-REVENUE PRODUCT SUBCATEGORIES
============================================================================
--Business question: Which five subcategories contribute the most revenue?
--Quotation marks around "Sub-Category" are needed because of the hyphen.
--ORDER BY ranks all subcategories; LIMIT 5 displays only the top five.
--This ranks revenue, not units sold or profitability.
--Evidence: Include in this saved SQL script
SELECT
    "Sub-Category",                               -- Product subcategory name.
    COUNT(*) AS sales_records,                    -- Number of sales rows.
    ROUND(SUM(Sales), 2) AS total_revenue          -- Total revenue per subcategory.
FROM superstore                                   -- Use all categories.
GROUP BY "Sub-Category"                           -- Combine matching subcategories.
ORDER BY total_revenue DESC                       -- Rank from most revenue.
LIMIT 5;                                         -- Show only five results.


---------------------------------------------------------------------------
4.5 ADDITIONAL ANALYSIS: TECHNOLOGY SUBCATEGORIES ABOVE 50,000 REVENUE
---------------------------------------------------------------------------
--Business question: Which Technology subcategories exceed 50,000 in sales?
--WHERE filters individual rows BEFORE grouping: only Technology remains.
--GROUP BY then creates one group for each Technology subcategory.
--HAVING filters groups AFTER aggregation, keeping those whose combined
--Sales exceeds 50,000. The threshold is strictly greater than 50,000.
--This demonstrates the difference between WHERE and HAVING.
SELECT
    "Sub-Category",                               -- Technology subcategory.
    COUNT(*) AS sales_records,                    -- Number of its sales rows.
    ROUND(SUM(Sales), 2) AS total_revenue          -- Its combined revenue.
FROM superstore                                   -- Start with all sales rows.
WHERE Category = 'Technology'                     -- Keep Technology rows only.
GROUP BY "Sub-Category"                           -- Aggregate by subcategory.
HAVING SUM(Sales) > 50000                         -- Keep qualifying groups.
ORDER BY total_revenue DESC;                      -- Highest revenue first.


============================================================================
 4.6 ANNUAL SALES TRENDS
============================================================================
--Business question: How does total sales revenue change from year to year?
--First inspect the stored Order Date values to confirm their format.
--SQLite's strftime('%Y', date) extracts the four-digit year from dates in a supported format such as YYYY-MM-DD.
--If dates are stored as DD/MM/YYYY, this version may return NULL years;convert the dates or adapt the query before using the annual results.
--Evidence: SQL_05_Annual_Sales.png

--Date-format check: display five Order Date values without changing them.
SELECT "Order Date"                              -- Display the original date text.
FROM superstore                                   -- Read imported rows.
LIMIT 5;                                         -- Inspect a small sample.

--Annual totals: run this version when Order Date is SQLite-compatible.
SELECT
    strftime('%Y', "Order Date") AS sales_year,    -- Extract year, e.g. 2017.
    COUNT(DISTINCT "Order ID") AS unique_orders,   -- Unique orders that year.
    ROUND(SUM(Sales), 2) AS total_revenue           -- Revenue recorded that year.
FROM superstore                                    -- Read the sales table.
GROUP BY strftime('%Y', "Order Date")              -- Combine rows in same year.
ORDER BY sales_year;                               -- Show years in ascending order.


============================================================================
END OF SECTION 4 SQL SCRIPT
============================================================================
