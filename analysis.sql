-- Financial statement analysis: TCS vs Infosys vs Wipro (Rs crore)
-- Works in MySQL 8+ and SQLite 3.25+

DROP TABLE IF EXISTS financials;
CREATE TABLE financials (
  company             VARCHAR(20) NOT NULL,
  fiscal_year         INT NOT NULL,
  revenue             DECIMAL(12,0),
  net_profit          DECIMAL(12,0),
  total_assets        DECIMAL(12,0),
  equity              DECIMAL(12,0),
  current_assets      DECIMAL(12,0),
  current_liabilities DECIMAL(12,0),
  total_debt          DECIMAL(12,0),
  operating_cash_flow DECIMAL(12,0),
  PRIMARY KEY (company, fiscal_year)
);

INSERT INTO financials VALUES
  ('TCS', 2022, 191754, 38327, 141514, 89139, 108310, 42351, 7818, 39949),
  ('TCS', 2023, 225458, 42147, 143651, 90424, 110270, 43558, 7688, 41965),
  ('TCS', 2024, 240893, 45908, 146449, 90489, 112984, 46104, 8021, 44338),
  ('TCS', 2025, 255324, 48553, 159629, 94756, 123011, 53001, 9392, 48908),
  ('TCS', 2026, 267021, 49210, 182372, 107240, 135705, 60914, 11283, 52094),
  ('Infosys', 2022, 121641, 22110, 117885, 75350, 67185, 33603, 5474, 23885),
  ('Infosys', 2023, 146767, 24095, 125816, 75407, 70881, 39186, 8299, 22467),
  ('Infosys', 2024, 153670, 26233, 137814, 88116, 89432, 38794, 8359, 25210),
  ('Infosys', 2025, 162990, 26713, 148903, 95818, 97099, 42850, 8227, 35694),
  ('Infosys', 2026, 178650, 29440, 155967, 92852, 103489, 52322, 9176, 33986),
  ('Wipro', 2022, 79093, 12219, 107918, 65816, 62075, 30833, 17593, 11080),
  ('Wipro', 2023, 90488, 11350, 117582, 78116, 66110, 26775, 17467, 13060),
  ('Wipro', 2024, 89760, 11045, 115246, 74988, 65066, 25246, 16465, 17622),
  ('Wipro', 2025, 89088, 13135, 128652, 82831, 77778, 28625, 19204, 16943),
  ('Wipro', 2026, 92624, 13197, 141926, 88537, 82635, 40323, 20291, 14932);

-- Query 1: yearly revenue growth
SELECT company, fiscal_year, revenue,
  ROUND(100.0 * (revenue - LAG(revenue) OVER w) / LAG(revenue) OVER w, 2) AS revenue_growth_pct
FROM financials
WINDOW w AS (PARTITION BY company ORDER BY fiscal_year);

-- Query 2: profitability, safety and cash ratios
SELECT company, fiscal_year,
  ROUND(100.0 * net_profit / revenue, 2) AS net_margin_pct,
  ROUND(1.0 * current_assets / current_liabilities, 2) AS current_ratio,
  ROUND(1.0 * total_debt / equity, 2) AS debt_to_equity,
  ROUND(1.0 * operating_cash_flow / net_profit, 2) AS cash_conversion
FROM financials
ORDER BY company, fiscal_year;

-- Query 3: return on average equity
SELECT company, fiscal_year,
  ROUND(100.0 * net_profit / ((equity + prev_equity) / 2.0), 2) AS roe_pct
FROM (
  SELECT f.*, LAG(equity) OVER (PARTITION BY company ORDER BY fiscal_year) AS prev_equity
  FROM financials f
) t
WHERE prev_equity IS NOT NULL;

-- Query 4: who had the best net margin in each year?
SELECT fiscal_year, company, ROUND(100.0 * net_profit / revenue, 2) AS net_margin_pct
FROM (
  SELECT f.*, RANK() OVER (PARTITION BY fiscal_year ORDER BY 1.0 * net_profit / revenue DESC) AS rnk
  FROM financials f
) t
WHERE rnk = 1
ORDER BY fiscal_year;
