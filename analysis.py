"""Financial statement analysis: TCS vs Infosys vs Wipro, FY2022-FY2026 (Rs crore)."""
from pathlib import Path
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parent.parent
df = pd.read_csv(ROOT / "data" / "financials.csv").sort_values(["company", "fiscal_year"])
g = df.groupby("company")

df["revenue_growth_%"] = g["revenue"].pct_change() * 100
df["net_margin_%"] = df["net_profit"] / df["revenue"] * 100
avg_equity = (df["equity"] + g["equity"].shift()) / 2
df["roe_%"] = df["net_profit"] / avg_equity * 100
df["current_ratio"] = df["current_assets"] / df["current_liabilities"]
df["debt_to_equity"] = df["total_debt"] / df["equity"]
df["cash_conversion"] = df["operating_cash_flow"] / df["net_profit"]

# Compare the four years FY2023-FY2026 (growth and average equity need a prior year)
ratios = ["net_margin_%", "roe_%", "current_ratio", "debt_to_equity", "cash_conversion"]
recent = df[df["fiscal_year"] >= 2023]
summary = recent.groupby("company")[ratios].mean()
first = g["revenue"].first()
last = g["revenue"].last()
summary.insert(0, "revenue_cagr_%", ((last / first) ** (1 / 4) - 1) * 100)

ranks = summary.rank(ascending=False)
ranks["debt_to_equity"] = summary["debt_to_equity"].rank(ascending=True)  # lower is better
summary["rank_total"] = ranks.sum(axis=1)
summary = summary.sort_values("rank_total")

out = ROOT / "report"
df.round(2).to_csv(out / "yearly_ratios.csv", index=False)
summary.round(2).to_csv(out / "summary.csv")

charts = {"revenue": "Revenue (Rs crore)", "net_margin_%": "Net profit margin (%)", "roe_%": "Return on equity (%)",
          "current_ratio": "Current ratio", "debt_to_equity": "Debt to equity", "cash_conversion": "Cash conversion"}
fig, axes = plt.subplots(3, 2, figsize=(10, 11))
for ax, (col, title) in zip(axes.flat, charts.items()):
    df.pivot(index="fiscal_year", columns="company", values=col).dropna().plot(ax=ax, marker="o")
    ax.set_title(title)
    ax.set_xlabel("")
    ax.set_xticks(ax.get_xticks().astype(int) if False else sorted(df.dropna(subset=[col])["fiscal_year"].unique()))
    ax.legend(title="")
    ax.grid(alpha=0.3)
fig.tight_layout()
fig.savefig(out / "charts.png", dpi=150)
print(summary.round(2).T.to_string())
