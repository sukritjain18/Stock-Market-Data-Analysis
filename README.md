<h1 align="center">📈 Stock Market Data Analysis</h1>

<p align="center">
  Analysis of Indian large-cap stocks and the NIFTY 50 using Python, SQL Server and Power BI.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Python-3776AB?style=flat&logo=python&logoColor=white" alt="Python">
  <img src="https://img.shields.io/badge/SQL%20Server-CC2927?style=flat&logo=microsoftsqlserver&logoColor=white" alt="SQL Server">
  <img src="https://img.shields.io/badge/Power%20BI-F2C811?style=flat&logo=powerbi&logoColor=black" alt="Power BI">
</p>

---


## 📌 Project Overview

This project analyses stock market information in order to analyse various aspects including share prices, returns and volumes. Python is used to gather and prepare the data for analysis. SQL is then used to query and analyse the stock market data. Finally Power BI is used to produce visualisations to present the data.

We aim to recognise and analyse patterns within stock market data and analyse the performance of different stocks to provide useful analysis.


## 🎯 Objectives

- Analyse past stock market information.
- Clean and prepare data for analysis.
- Compute daily and monthly stock returns.
- Analyse stock market moving average and volatility.
- Compare performance of different stocks.
- Produce interactive visualisation dashboards.
  

## 🛠️ Technologies & Tools

- **Programming:** Python
- **Data Analysis:** Pandas, NumPy
- **Visualisation:** Matplotlib, Seaborn
- **Database:** Microsoft SQL Server
- **Query:** SQL
- **Business Intelligence:** Microsoft Power BI
- **Data Processing:** Power Query, DAX
- **Development:** Jupyter Notebook
- **Version Control:** Git & GitHub


## 📊 Dataset

Historical stock market data was obtained via Yahoo Finance (using the yfinance tool).

**Companies / Indices analysed:**

- Reliance Industries
- Tata Consultancy Services (TCS)
- HDFC Bank
- ITC
- Larsen & Toubro (L&T)
- NIFTY 50 Index

**From:** Jan 2023 - Dec 2025.

**The following data was captured:**

- Date
- Open
- High
- Low
- Close
- Adj Close
- Volume


## ⚙️ Project Workflow

Data was gathered using Python along with the yfinance tool. Data was obtained for a range of Indian stocks together with the NIFTY 50 index. Individual stock data was then merged to produce one overall data set.

Data was then cleaned and prepared for analysis. Further columns were also added to the data sets to support analysis.

Exploratory Data Analysis was undertaken to analyse:

- Share price history
- Daily and monthly returns
- Trading volumes
- Moving average and volatility - for stocks
- Performance of stocks (for the chosen time period)

Processed data was loaded into Microsoft SQL Server. Queries were run to further analyse stock price information, returns and volume. Views were also produced to support analysis.

Interactive dashboards were produced to display stock market analysis. Analysis was undertaken of stock price and monthly stock performance. Normalised stock performance was compared. Analysis was also carried out to assess the relationship between risk and return together with analysing monthly returns.


## 📁 Repository Structure

```text
Stock-Market-Data-Analysis/
│
├── data/
│   ├── raw/
│   ├── processed/
│   ├── average_monthly_returns.csv
│   ├── stock_market_combined.csv
│   └── stock_market_monthly.csv
│
├── notebooks/
│   └── stock_market_analysis.ipynb
│
├── powerbi/
│   └── Stock_Market_Dashboard.pbix
│
├── sql/
│   ├── Queries.sql
│   └── stock_market_analysi.sql
│
└── README.md
```


## Future enhancements

- Introduce further analysis parameters.
- Include more stocks and analyse a longer time period.
- Further develop SQL queries.
- Continue to analyse (and derive further insight from) stocks.


## Author

**Sukrit Jain**  
B Tech - Computer Science Engineering  
