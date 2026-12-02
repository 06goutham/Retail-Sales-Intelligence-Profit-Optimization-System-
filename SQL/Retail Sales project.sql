SELECT * FROM Superstore_sales;
---Display the first 100 records
SELECT TOP (100) *
FROM Superstore_sales;
---Count the number of rows
SELECT COUNT(*) AS Total_Rows
FROM Superstore_sales;
---Check for duplicate row IDs
SELECT
    Row_ID,
    COUNT(*) AS Duplicate_Count
FROM Superstore_sales
GROUP BY Row_ID
HAVING COUNT(*) > 1
ORDER BY Duplicate_Count DESC;
---Check missing values in important columns
SELECT
    SUM(CASE WHEN Order_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Order_ID,
    SUM(CASE WHEN Order_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Order_Date,
    SUM(CASE WHEN Product_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Product_ID,
    SUM(CASE WHEN Sales IS NULL THEN 1 ELSE 0 END) AS Missing_Sales,
    SUM(CASE WHEN Profit IS NULL THEN 1 ELSE 0 END) AS Missing_Profit
FROM Superstore_sales;
---Find records with negative sales or quantity
SELECT *
FROM Superstore_sales
WHERE Sales < 0 OR Quantity <= 0;
---Calculate total sales, profit, orders, and profit margin
SELECT
    CAST(SUM(Sales) AS DECIMAL(18,2)) AS Total_Sales,
    CAST(SUM(Profit) AS DECIMAL(18,2)) AS Total_Profit,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    SUM(Quantity) AS Total_Units_Sold,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percent,
    CAST(
        SUM(Sales) / NULLIF(COUNT(DISTINCT Order_ID), 0)
        AS DECIMAL(18,2)
    ) AS Average_Order_Value
FROM Superstore_sales;

---Calculate sales and profit by year
SELECT
    YEAR(Order_Date) AS Order_Year,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percent
FROM Superstore_sales
WHERE Order_Date IS NOT NULL
GROUP BY YEAR(Order_Date)
ORDER BY Order_Year;
---Category-level performance
SELECT
    Category,
    SUM(Quantity) AS Units_Sold,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percent
FROM Superstore_sales
GROUP BY Category
ORDER BY Total_Profit DESC;
---Subcategories with negative total profit
SELECT
    Category,
    Sub_Category,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM Superstore_sales
GROUP BY Category, Sub_Category
HAVING SUM(Profit) < 0
ORDER BY Total_Profit ASC;
---Top 10 products by profit
SELECT TOP (10)
    Product_ID,
    Product_Name,
    SUM(Quantity) AS Units_Sold,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM Superstore_sales
GROUP BY Product_ID, Product_Name
ORDER BY Total_Profit DESC;
---Bottom 10 products by profit
SELECT TOP (10)
    Product_ID,
    Product_Name,
    SUM(Quantity) AS Units_Sold,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM Superstore_sales
GROUP BY Product_ID, Product_Name
ORDER BY Total_Profit ASC;
---Rank products within each category
WITH ProductPerformance AS
(
    SELECT
        Category,
        Product_ID,
        Product_Name,
        SUM(Sales) AS Total_Sales,
        SUM(Profit) AS Total_Profit
    FROM Superstore_sales
    GROUP BY Category, Product_ID, Product_Name
)
SELECT
    Category,
    Product_ID,
    Product_Name,
    Total_Sales,
    Total_Profit,
    DENSE_RANK() OVER (
        PARTITION BY Category
        ORDER BY Total_Profit DESC
    ) AS Profit_Rank
FROM ProductPerformance
ORDER BY Category, Profit_Rank;
---Compare discount bands
WITH DiscountAnalysis AS
(
    SELECT
        CASE
            WHEN Discount = 0 THEN '0% - No Discount'
            WHEN Discount <= 0.10 THEN 'Above 0% to 10%'
            WHEN Discount <= 0.20 THEN 'Above 10% to 20%'
            WHEN Discount <= 0.30 THEN 'Above 20% to 30%'
            ELSE 'Above 30%'
        END AS Discount_Band,
        Sales,
        Profit,
        Quantity
    FROM Superstore_sales
    WHERE Discount IS NOT NULL
)
SELECT
    Discount_Band,
    SUM(Quantity) AS Units_Sold,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percent
FROM DiscountAnalysis
GROUP BY Discount_Band
ORDER BY
    CASE Discount_Band
        WHEN '0% - No Discount' THEN 1
        WHEN 'Above 0% to 10%' THEN 2
        WHEN 'Above 10% to 20%' THEN 3
        WHEN 'Above 20% to 30%' THEN 4
        ELSE 5
    END;

---Find individual records with negative profit

SELECT
    Order_ID,
    Order_Date,
    Product_Name,
    Category,
    Sub_Category,
    Region,
    Sales,
    Discount,
    Profit
FROM Superstore_sales
WHERE Profit < 0
ORDER BY Profit ASC;
---Compare profit at each exact discount level

SELECT
    Discount,
    COUNT(*) AS Transaction_Lines,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percent
FROM Superstore_sales
WHERE Discount IS NOT NULL
GROUP BY Discount
ORDER BY Discount;
---Sales and profit by region
SELECT
    Region,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percent
FROM Superstore_sales
GROUP BY Region
ORDER BY Total_Profit DESC;
---Performance by customer segment

SELECT
    Segment,
    COUNT(DISTINCT Customer_ID) AS Unique_Customers,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    CAST(
        SUM(Sales) / NULLIF(COUNT(DISTINCT Order_ID), 0)
        AS DECIMAL(18,2)
    ) AS Average_Order_Value
FROM Superstore_sales
GROUP BY Segment
ORDER BY Total_Profit DESC;
---State-level performance
SELECT
    State,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percent
FROM Superstore_sales
GROUP BY State
ORDER BY Total_Profit ASC;
---Top 10 customers by profit
SELECT TOP (10)
    Customer_ID,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    COUNT(DISTINCT Order_ID) AS Total_Orders
FROM Superstore_sales
GROUP BY Customer_ID
ORDER BY Total_Profit DESC;

---Monthly sales and profit
SELECT
    DATEFROMPARTS(
        YEAR(Order_Date),
        MONTH(Order_Date),
        1
    ) AS Order_Month,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    CAST(
        100.0 * SUM(Profit) / NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percent
FROM Superstore_sales
WHERE Order_Date IS NOT NULL
GROUP BY
    YEAR(Order_Date),
    MONTH(Order_Date)
ORDER BY Order_Month;
---Year-over-year sales growth
WITH YearlySales AS
(
    SELECT
        YEAR(Order_Date) AS Sales_Year,
        SUM(Sales) AS Total_Sales
    FROM Superstore_sales
    WHERE Order_Date IS NOT NULL
    GROUP BY YEAR(Order_Date)
),
SalesComparison AS
(
    SELECT
        Sales_Year,
        Total_Sales,
        LAG(Total_Sales) OVER (
            ORDER BY Sales_Year
        ) AS Previous_Year_Sales
    FROM YearlySales
)
SELECT
    Sales_Year,
    Total_Sales,
    Previous_Year_Sales,
    CAST(
        100.0 * (Total_Sales - Previous_Year_Sales)
        / NULLIF(Previous_Year_Sales, 0)
        AS DECIMAL(10,2)
    ) AS Sales_Growth_Percent
FROM SalesComparison
ORDER BY Sales_Year;
----Year-over-year profit growth
WITH YearlyProfit AS
(
    SELECT
        YEAR(Order_Date) AS Profit_Year,
        SUM(Profit) AS Total_Profit
    FROM Superstore_sales
    WHERE Order_Date IS NOT NULL
    GROUP BY YEAR(Order_Date)
),
ProfitComparison AS
(
    SELECT
        Profit_Year,
        Total_Profit,
        LAG(Total_Profit) OVER (
            ORDER BY Profit_Year
        ) AS Previous_Year_Profit
    FROM YearlyProfit
)
SELECT
    Profit_Year,
    Total_Profit,
    Previous_Year_Profit,
    CAST(
        100.0 * (Total_Profit - Previous_Year_Profit)
        / NULLIF(Previous_Year_Profit, 0)
        AS DECIMAL(10,2)
    ) AS Profit_Growth_Percent
FROM ProfitComparison
ORDER BY Profit_Year;
----Average order value by region
WITH OrderTotals AS
(
    SELECT
        Order_ID,
        Region,
        SUM(Sales) AS Order_Sales
    FROM Superstore_sales
    GROUP BY Order_ID, Region
)
SELECT
    Region,
    COUNT(*) AS Total_Orders,
    SUM(Order_Sales) AS Total_Sales,
    CAST(
        AVG(Order_Sales)
        AS DECIMAL(18,2)
    ) AS Average_Order_Value
FROM OrderTotals
GROUP BY Region
ORDER BY Average_Order_Value DESC;
---Average shipping duration by shipping mode
WITH OrderShipping AS
(
    SELECT DISTINCT
        Order_ID,
        Order_Date,
        Ship_Date,
        Ship_Mode
    FROM Superstore_sales
    WHERE Order_Date IS NOT NULL
      AND Ship_Date IS NOT NULL
)
SELECT
    Ship_Mode,
    COUNT(*) AS Total_Orders,
    CAST(
        AVG(
            CAST(DATEDIFF(DAY, Order_Date, Ship_Date) AS DECIMAL(10,2))
        )
        AS DECIMAL(10,2)
    ) AS Average_Shipping_Days
FROM OrderShipping
GROUP BY Ship_Mode
ORDER BY Average_Shipping_Days;
---Sales and profit by city
SELECT
    City,
    State,
    Region,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM Superstore_sales
GROUP BY City, State, Region
ORDER BY Total_Profit ASC;

----Monthly performance by region
SELECT
    DATEFROMPARTS(
        YEAR(Order_Date),
        MONTH(Order_Date),
        1
    ) AS Order_Month,
    Region,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM Superstore_sales
WHERE Order_Date IS NOT NULL
GROUP BY
    YEAR(Order_Date),
    MONTH(Order_Date),
    Region
ORDER BY Order_Month, Region;
