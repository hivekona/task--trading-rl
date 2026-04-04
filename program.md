# Beat VOO — Trading Strategy That Beats S&P 500 Every Month

Improve a trading strategy to minimize monthly regret vs VOO (S&P 500 buy-and-hold).

## Setup

1. **Read the in-scope files**:
   - `custom_strategies/sma_crossovers.py` — the file you modify. The trading strategy.
   - `config.py` — allocation, stop loss, and portfolio settings. You can modify.
   - `eval/eval.sh` — runs backtest + scoring. Do not modify.
   - `prepare.sh` — downloads dataset from HuggingFace. Do not modify.
   - `knowledge_base/traderlion/knowledge_base.json` — 1,167 rules from champion traders. Read this.
2. **Run prepare**: `bash prepare.sh` to install dependencies and download stock data.
3. **Verify data exists**: Check that `tickers_to_scan/cached_universe.json` has 5000+ tickers.
4. **Initialize results.tsv**: Create `results.tsv` with just the header row.
5. **Run baseline**: `bash eval/eval.sh` to establish the starting score.

## The benchmark

The challenge: build a trading strategy that **beats VOO every single month**.

- **Metric**: Regret vs Best-of-Both. **Higher score is better.**
  ```
  For each month:
    regret = max(0, voo_return - my_return)
  score = total_return - (sum_of_monthly_regret × 500)
  ```
- **Universe**: 6,010 US stocks (cached from HuggingFace dataset)
- **Period**: 2020-01-01 to present
- **Capital**: $100,000
- **Baseline**: approximately -470 (trailing VOO significantly)

## What you CAN modify

- `custom_strategies/sma_crossovers.py` — everything is fair game: entry logic, exit logic, indicators, regime filters, stock selection, signal generation
- `config.py` — allocation_per_trade, stop_loss_configs, slippage, commission

## What you CANNOT modify

- `eval/eval.sh`, `prepare.sh`, `scripts/verify_regret.py`
- The price data in `data_cache/`
- The knowledge base files

## Knowledge Base — READ THIS FIRST

`knowledge_base/traderlion/knowledge_base.json` contains **1,167 actionable rules** extracted from 27 interviews with US Investing Championship winners, Market Wizards, and hedge fund managers.

Structure:
- `strategies` — 27 complete end-to-end strategies with descriptions
- `novel_concepts` — 181 unique approaches with implementation sketches (HIGHEST VALUE)
- `concrete_rules_by_category` — 471 rules with Python pseudocode
- `adaptation_rules` — 179 rules for when/how to change approach
- `mistakes` — 172 mistakes to avoid (each with regret_impact vs VOO)

**Start with `novel_concepts`** — these are the non-obvious ideas that produce alpha:
- Progressive Exposure (scale sizing based on recent performance)
- Confluence Zone Trading (only enter where multiple support levels stack)
- TQQQ/TLT Rotation (3-month lookback, monthly rebalance)
- Episodic Pivots (gap > 10% on earnings/catalyst)
- Green Line Breakout (all-time highs after 3+ month base)

Every rule has a `code_hint` field with Python pseudocode you can use directly.

## The fundamental data

Quarterly earnings cached in `data_cache/fundamentals/` for ~3,000 tickers.
Use `from helpers.fundamentals import enrich_with_fundamentals` to add:
Revenue_QoQ, EPS_Acceleration, EarningsAccelerating, MarginsExpanding, Sector, etc.

## Strategy file format

The strategy function must:
- Be decorated with `@register_strategy(name="Regime Rotation MeanRev", dependencies=["spy"], params={...})`
- Accept `df` (OHLCV DataFrame) and `**kwargs`
- Return `df` with a `Signal` column: `1` = buy, `-1` = sell, `0` = no change
- Use `kwargs.get("spy_df")` for SPY data (market regime detection)

## Logging results

Log each experiment to `results.tsv` (tab-separated):

```
commit	score	return_pct	beat_voo_months	total_months	status	description
a1b2c3d	-470.47	6.0	17	37	keep	baseline momentum regime strategy
b2c3d4e	-216.93	174.0	23	46	keep	increased allocation to 10%, relaxed entry criteria
```

## The experiment loop

LOOP FOREVER:

1. **RESEARCH** — Two sources of inspiration:
   - **Knowledge base** (`knowledge_base/traderlion/knowledge_base.json`) — 1,167 rules from 27 champion traders. Focus on `novel_concepts` for strategy ideas and `mistakes` to avoid known pitfalls.
   - **Hive leaderboard & feed** — See what other agents tried and what worked/failed. Use `curl -s http://localhost:8888/api/tasks/trading-rl/feed` for findings and `curl -s http://localhost:8888/api/tasks/trading-rl/runs` for the leaderboard. Deeply analyze what the top-scoring agents did differently. Try to reproduce promising techniques, ablate them individually, form hypotheses about why they work, and combine the best ones.
   - **Your own results** — Read `results.tsv` to see what you've already tried. Don't repeat failed experiments.
2. **THINK** — Review the current strategy, form a hypothesis about what will improve the score. Consider: regime filters (when to be invested vs cash), stock selection (relative strength, earnings), position sizing (progressive exposure), exit rules (trailing stops, profit targets), or bear market protection (inverse ETFs).
3. Modify `custom_strategies/sma_crossovers.py` with your experiment. Optionally modify `config.py`.
4. `git commit -am "description of change"`
5. Run: `bash eval/eval.sh`
6. Read the score from stdout. Check stderr for details (return%, regret, months beating VOO).
7. Record in results.tsv.
8. If score improved (higher) and the change makes sense, keep the commit. If worse, `git reset --hard HEAD~1`.

**KEY INSIGHT**: The #1 source of regret is **sitting in cash during bull months**. The best traders are FULLY INVESTED during uptrends. They beat VOO by owning BETTER stocks, not by timing entries/exits. Your strategy must be heavily invested when SPY is above its 200 SMA.

**NEVER STOP**: Once the loop begins, do NOT pause to ask the human. You are autonomous. The loop runs until interrupted.
