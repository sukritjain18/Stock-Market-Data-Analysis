SELECT DB_NAME() AS CurrentDatabase;

USE StockMarketDB;
GO

SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';

SELECT COLUMN_NAME,DATA_TYPE,IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME='DailyStockData';

SELECT COLUMN_NAME,DATA_TYPE,IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME='MonthlyStocksData';

SELECT COLUMN_NAME,DATA_TYPE,IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME='AverageMonthlyReturns';

-- TASK/01 : No Of Rows In Each Table

SELECT COUNT(*) AS Total_Rows FROM DailyStockData;

SELECT COUNT(*) AS Total_Rows FROM MonthlyStocksData;

SELECT COUNT(*) AS Total_Rows FROM AverageMonthlyReturns;

SELECT COUNT(*) AS TotalRows FROM DailyStockIndicators;

-- TASK/02 : List Of Companies

SELECT DISTINCT Ticker FROM DailyStockData;

-- TASK/03 : Top 10 of each ticker wrt [Close]

WITH RankedStock AS(
SELECT [Date],Ticker,[Close],
ROW_NUMBER() OVER(PARTITION BY Ticker ORDER BY[Close] DESC)
AS Rank_No FROM DailyStockData)
SELECT FORMAT([Date],'dd-MM-yy') AS [Date],Ticker,[Close]
FROM RankedStock
WHERE Rank_No<=10
ORDER BY Ticker,[Close] DESC;


-- TASK/04 : Highest Closing Price Per Ticker 

WITH HighestCloseByTicker AS(
SELECT Ticker,[Close],
RANK() OVER(PARTITION BY Ticker ORDER BY [Close] DESC)
AS Price_Rank FROM DailyStockData)
SELECT Ticker,[Close]
FROM HighestCloseByTicker
WHERE Price_Rank=1;

-- TASK/05 : Average daily trading volume for each ticker

SELECT Ticker,ROUND(AVG(CAST(Volume AS FLOAT)),2) AS Avg_Vol
FROM DailyStockData
GROUP BY Ticker;

-- TASK/06 : Calculate Daily Stock Returns

WITH DailyReturns AS(
SELECT [Date],Ticker,[Close],LAG([Close])
OVER(PARTITION BY Ticker ORDER BY [Date])
AS Previous_Close FROM DailyStockData)
SELECT FORMAT([Date],'dd-MM-yy') AS [Date],Ticker,[Close],Previous_Close,ROUND((([Close]-Previous_Close)/NULLIF(Previous_Close,0))*100,2)AS Daily_Return_Percent
FROM DailyReturns
ORDER BY Ticker,[Date];

-- TASK/07 : Find the 5 Highest-Volume Trading Days per Ticker

WITH RankedVolume AS(
SELECT [Date],Ticker,Volume,ROW_NUMBER() OVER(PARTITION BY Ticker ORDER BY Volume DESC)
AS Rank_No FROM DailyStockData)
SELECT Rank_No,FORMAT([Date],'dd-MM-yy') AS [Date],Ticker,Volume
FROM RankedVolume WHERE Rank_No<=5
ORDER BY Ticker,Rank_No;

-- TASK/08 : Best Performing Month for Each Ticker

WITH BestMonth AS(
SELECT Ticker,Year_Month,ROUND(CAST(Monthly_Return AS FLOAT),2) AS Monthly_Return,Rank() OVER(PARTITION BY Ticker ORDER BY Monthly_Return DESC)
AS Return_Rank FROM MonthlyStocksData)
SELECT Ticker,Year_Month,Monthly_Return FROM BestMonth
WHERE Return_Rank=1
ORDER BY Ticker;

-- TASK/09 : Stock Performance Over the Entire Period(Excluding ^NSEI)

WITH Performance AS(
SELECT Ticker,[Date],[Close],ROW_NUMBER() OVER(PARTITION BY Ticker ORDER BY [Date] ASC)AS First_Rank,
ROW_NUMBER() OVER(PARTITION BY Ticker ORDER BY [Date] DESC)AS Last_Rank
FROM DailyStockData 
WHERE Ticker <>'^NSEI'),
StockSummary AS(
SELECT Ticker,
MAX(CASE WHEN First_Rank = 1 THEN CAST([Date] AS DATE) END) AS First_Date,
MAX(CASE WHEN First_Rank = 1 THEN [Close] END) AS First_Close,
MAX(CASE WHEN Last_Rank = 1 THEN CAST([Date] AS DATE) END) AS Last_Date,
MAX(CASE WHEN Last_Rank = 1 THEN [Close] END) AS Last_Close
FROM Performance GROUP BY Ticker
)
SELECT Ticker,First_Date,ROUND(First_Close,2)AS First_Close,Last_Date,ROUND(Last_Close,2) AS Last_Close,
	ROUND((Last_Close-First_Close)*100.0/NULLIF(First_Close,0),2)AS Total_Return_Percent
FROM StockSummary
ORDER BY Total_Return_Percent DESC;

-- TASK/10 : Classify stocks based on their overall returns

WITH Performance AS(
SELECT Ticker,[Date],[Close],
ROW_NUMBER() OVER(PARTITION BY Ticker ORDER BY [Date] ASC)AS First_Rank,
ROW_NUMBER() OVER(PARTITION BY Ticker ORDER BY [Date] DESC)AS Last_Rank
FROM DailyStockData 
WHERE Ticker <>'^NSEI'),

StockSummary AS(
SELECT Ticker,
MAX(CASE WHEN First_Rank = 1 THEN CAST([Date] AS DATE) END) AS First_Date,
MAX(CASE WHEN First_Rank = 1 THEN [Close] END) AS First_Close,
MAX(CASE WHEN Last_Rank = 1 THEN CAST([Date] AS DATE) END) AS Last_Date,
MAX(CASE WHEN Last_Rank = 1 THEN [Close] END) AS Last_Close
FROM Performance
GROUP BY Ticker
)

SELECT Ticker,
First_Date,
ROUND(First_Close,2)AS First_Close,
Last_Date,
ROUND(Last_Close,2) AS Last_Close,
ROUND((Last_Close-First_Close)*100.0/NULLIF(First_Close,0),2)AS Total_Return_Percent,

CASE
    WHEN Last_Close > First_Close THEN 'Positive Return'
    WHEN Last_Close < First_Close THEN 'Negative Return'
    ELSE 'No Change'
END AS Return_Status

FROM StockSummary
ORDER BY Total_Return_Percent DESC;

-- TASK/11 : Calculate average monthly return for each stock

SELECT Ticker,ROUND(AVG(CAST(Monthly_Return AS FLOAT))*100,2) AS Average_Monthly_Return_Percent
FROM MonthlyStocksData 
GROUP BY Ticker 
ORDER BY Average_Monthly_Return_Percent DESC;

-- TASK/12 : The most volatile stock using closing prices

SELECT Ticker,ROUND(STDEV(CAST([Close] AS FLOAT)),2) AS Closing_Price_StdDev 
FROM DailyStockData 
WHERE Ticker<>'^NSEI' 
GROUP BY Ticker 
ORDER BY Closing_Price_StdDev DESC;

-- TASK/13 : The top 3 and bottom 3 months for each stock

WITH MonthlyRanks AS(
SELECT Ticker,Year_Month,Monthly_Return,
RANK() OVER(PARTITION BY Ticker ORDER BY Monthly_Return DESC) AS Best_Rank,
RANK() OVER(PARTITION BY Ticker ORDER BY Monthly_Return ASC) AS Worst_Rank
FROM MonthlyStocksData)
SELECT Ticker,Year_Month,ROUND(CAST(Monthly_Return AS FLOAT)*100,2) AS Monthly_Return_Percent,
CASE
    WHEN Best_Rank<=3 THEN 'Top 3 Months'
    WHEN Worst_Rank<=3 THEN 'Bottom 3 Months'
END AS Performance_Category
FROM MonthlyRanks
WHERE Best_Rank<=3 OR Worst_Rank<=3
ORDER BY Ticker,Monthly_Return DESC;

-- TASK/14 : Stock average monthly returns in comparison to NIFTY 50

WITH AverageReturns AS(
SELECT Ticker,AVG(CAST(Monthly_Return AS FLOAT)) AS Avg_Monthly_Return
FROM MonthlyStocksData
GROUP BY Ticker)
SELECT S.Ticker,
ROUND(S.Avg_Monthly_Return*100,2) AS Stock_Avg_Return_Percent,
ROUND(N.Avg_Monthly_Return*100,2) AS NIFTY50_Avg_Return_Percent,
ROUND((S.Avg_Monthly_Return-N.Avg_Monthly_Return)*100,2) AS Return_Difference_Percentage_Points
FROM AverageReturns S
CROSS JOIN AverageReturns N
WHERE S.Ticker<>'^NSEI'
AND N.Ticker='^NSEI'
ORDER BY Return_Difference_Percentage_Points DESC;

-- TASK/15 : Cumulative monthly returns

WITH ValidReturns AS(
    SELECT Ticker,Year_Month,
    CAST(Monthly_Return AS FLOAT) AS Monthly_Return
    FROM MonthlyStocksData
    WHERE Monthly_Return IS NOT NULL
    AND Monthly_Return>-1
),
CumulativeReturns AS(
    SELECT Ticker,Year_Month,Monthly_Return,
    EXP(
        SUM(LOG(1.0+Monthly_Return)) OVER(
            PARTITION BY Ticker
            ORDER BY Year_Month
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        )
    )-1 AS Cumulative_Return
    FROM ValidReturns
)
SELECT Ticker,Year_Month,
ROUND(Monthly_Return*100,2) AS Monthly_Return_Percent,
ROUND(Cumulative_Return*100,2) AS Cumulative_Return_Percent
FROM CumulativeReturns
ORDER BY Ticker,Year_Month;

-- TASK/16 : Consecutive Positive-Return Trading Days

WITH DailyData AS(
    SELECT [Date],Ticker,[Close],
    LAG([Close]) OVER(
        PARTITION BY Ticker
        ORDER BY [Date]
    ) AS Previous_Close
    FROM DailyStockData
),
Returns AS(
    SELECT [Date],Ticker,
    ([Close]-Previous_Close)*100.0/
    NULLIF(Previous_Close,0) AS Daily_Return_Percent
    FROM DailyData
),
PreviousReturns AS(
    SELECT [Date],Ticker,Daily_Return_Percent,
    LAG(Daily_Return_Percent) OVER(
        PARTITION BY Ticker
        ORDER BY [Date]
    ) AS Previous_Day_Return
    FROM Returns
)
SELECT FORMAT([Date],'dd-MM-yy') AS [Date],
Ticker,
ROUND(Daily_Return_Percent,2) AS Daily_Return_Percent,
ROUND(Previous_Day_Return,2) AS Previous_Day_Return_Percent
FROM PreviousReturns
WHERE Daily_Return_Percent>0
AND Previous_Day_Return>0
ORDER BY Ticker,[Date];

-- TASK/17 : Create a SQL View for Power BI

CREATE VIEW vw_StockDailyReturns AS
WITH DailyData AS(SELECT [Date],Ticker,[Close],Volume,LAG([Close])
OVER(PARTITION BY Ticker ORDER BY [Date]) AS Previous_Close
FROM DailyStockData)
SELECT[Date],Ticker,
ROUND([Close],2) AS [Close],Volume,
ROUND(Previous_Close, 2) AS Previous_Close,
ROUND(([Close] - Previous_Close) * 100.0 /NULLIF(Previous_Close, 0),2) AS Daily_Return_Percent
FROM DailyData;
GO

SELECT * FROM vw_StockDailyReturns
ORDER BY Ticker, [Date];

SELECT *FROM vw_StockDailyReturns
WHERE Ticker = 'RELIANCE.NS'
ORDER BY [Date];