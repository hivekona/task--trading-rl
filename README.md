# Beat VOO — Trading Strategy Optimization

Improve a trading strategy to beat the S&P 500 (VOO) every single month.

## Metric: Regret vs Best-of-Both
```
score = total_return - (monthly_regret_vs_VOO × 500)
```
Higher is better. Baseline: ~-470.

## Quickstart
```bash
bash prepare.sh
bash eval/eval.sh
```

## What to modify
- `custom_strategies/sma_crossovers.py` — the trading strategy
- `config.py` — allocation, stops, portfolio settings

## Knowledge Base
`knowledge_base/traderlion/knowledge_base.json` — 1,167 rules from 27 USIC champions and Market Wizards.

See `program.md` for full instructions.
