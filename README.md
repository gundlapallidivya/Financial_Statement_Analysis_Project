# Financial Statement Analysis: TCS vs Infosys vs Wipro (FY2022-FY2026)

**Question:** which company has been financially strongest over five years?
**Result:** TCS ranks first, Infosys second, Wipro third (equal-weight scorecard).

## Files
| Folder | Contents |
|---|---|
| data/ | financials.csv: inputs in Rs crore |
| excel/ | Workbook with data, ratio formulas, ranking, charts and sources |
| sql/ | Table, data and four queries (MySQL 8+ or SQLite) |
| python/ | analysis.py: ratios, ranking and charts |
| report/ | Written report (PDF), charts and result tables |

## How to run
- Python: `pip install pandas matplotlib`, then `python python/analysis.py`
- MySQL: create a database, then run `sql/analysis.sql`

## Power BI dashboard (build this yourself, about an hour)
1. Get data > Text/CSV > data/financials.csv
2. Create these measures (Modeling > New measure):

    Net Margin = DIVIDE(SUM(financials[net_profit]), SUM(financials[revenue]))
    Current Ratio = DIVIDE(SUM(financials[current_assets]), SUM(financials[current_liabilities]))
    Debt to Equity = DIVIDE(SUM(financials[total_debt]), SUM(financials[equity]))
    Cash Conversion = DIVIDE(SUM(financials[operating_cash_flow]), SUM(financials[net_profit]))
    ROE =
        VAR y = SELECTEDVALUE(financials[fiscal_year])
        VAR prev = CALCULATE(SUM(financials[equity]), FILTER(ALL(financials[fiscal_year]), financials[fiscal_year] = y - 1))
        RETURN IF(NOT ISBLANK(prev), DIVIDE(SUM(financials[net_profit]), (SUM(financials[equity]) + prev) / 2))

3. Page 1: revenue, net margin and ROE by year (line charts, company as legend)
4. Page 2: current ratio and debt to equity
5. Page 3: operating cash flow and cash conversion
6. Add a company slicer to each page

## Interview questions to practise
- **Why TCS?** Best margin, return on equity and debt to equity.
- **Why average equity for ROE?** Profit is earned across the year, so the average of opening and closing equity is fairer.
- **What does cash conversion above 1 mean?** Operating cash flow was higher than net profit.
- **Is a high current ratio always good?** No. It can also mean assets are sitting idle.
- **What would you improve?** Add valuation ratios, more companies and check every figure against annual reports.

## Note
TCS and Wipro figures are from stockanalysis.com (secondary source). Infosys figures are from its published statements. See the Sources sheet.
