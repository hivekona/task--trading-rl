#!/bin/bash
set -euo pipefail

echo "=== Preparing Beat VOO Environment ==="

cd "$(dirname "$0")/.."

# Install dependencies
pip install -r requirements.txt
pip install datasets pyarrow

# Download price data from HuggingFace (6000+ US stocks)
echo "Downloading stock price data from HuggingFace..."
python3 -c "
import pandas as pd, os, json
from datetime import datetime
from datasets import load_dataset

if os.path.exists('tickers_to_scan/cached_universe.json'):
    with open('tickers_to_scan/cached_universe.json') as f:
        existing = json.load(f)
    if len(existing) > 5000:
        print(f'Already have {len(existing)} tickers cached. Skipping download.')
        exit(0)

print('Loading dataset...')
ds = load_dataset('paperswithbacktest/Stocks-Daily-Price', split='train')
df = ds.to_pandas()
df['date'] = pd.to_datetime(df['date'])
df = df[df['date'] >= '2019-06-01']

end_str = datetime.now().strftime('%Y-%m-%d')
saved = 0
for symbol, group in df.groupby('symbol'):
    group = group.sort_values('date')
    if len(group) < 250:
        continue
    out = pd.DataFrame({
        'Open': group['open'].values,
        'High': group['high'].values,
        'Low': group['low'].values,
        'Close': group['adj_close'].values,
        'Volume': group['volume'].values,
    }, index=pd.DatetimeIndex(group['date'].values, name='Datetime'))
    out.to_parquet(f'data_cache/{symbol}_2020-01-01_{end_str}_D_1.parquet')
    saved += 1

# Build universe JSON
all_tickers = sorted(set(
    f.split('_2020')[0] for f in os.listdir('data_cache')
    if f.endswith('_D_1.parquet') and not f.startswith('_') and not f.startswith('I_')
))
with open('tickers_to_scan/cached_universe.json', 'w') as f:
    json.dump(all_tickers, f)
print(f'Cached {saved} tickers, universe: {len(all_tickers)}')
"

# Verify data
echo "Verifying data..."
python3 -c "
import json
with open('tickers_to_scan/cached_universe.json') as f:
    t = json.load(f)
print(f'Universe: {len(t)} tickers')
assert len(t) > 1000, f'Too few tickers: {len(t)}'

import os
spy = [f for f in os.listdir('data_cache') if f.startswith('SPY_')]
assert spy, 'SPY data not found'
print('SPY data: OK')

kb = os.path.exists('knowledge_base/traderlion/knowledge_base.json')
print(f'Knowledge base: {\"OK\" if kb else \"MISSING\"}')"

echo "=== Preparation Complete ==="
