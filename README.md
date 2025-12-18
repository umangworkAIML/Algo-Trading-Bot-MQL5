# Algo Trend Scalper (MQL5) 📈

**Developer:** Umang Khavda
**Strategy:** Golden Cross Trend Following
**Market:** EURUSD (Forex)
**Timeframe:** M15

## 🚀 Project Overview
This is a fully automated trading robot (Expert Advisor) written in MQL5 (C++ based language) for the MetaTrader 5 platform. It uses a custom-optimized Moving Average Crossover strategy to capture trends in the Forex market while strictly managing risk.

## ⚙️ Key Features
* **Strategy:** Trades when the Fast MA (60) crosses the Slow MA (110).
* **Risk Management:** Built-in Stop Loss (50 Pips) and Take Profit (100 Pips).
* **Trend Filtering:** Uses confirmed closed candles to prevent "repainting" signals.
* **Optimization:** Backtested and optimized on 2024-2025 market data.

## 📊 Backtest Results (2024-2025)
* **Net Profit:** $1,290+ (on $10k deposit)
* **Drawdown:** < 2.5% (Extremely Safe)
* **Profit Factor:** 2.05
* **Sharpe Ratio:** 4.21

## 🛠️ How to Use
1.  Download the `.mq5` file.
2.  Open MetaTrader 5 > MetaEditor.
3.  Compile the file.
4.  Attach to **EURUSD M15** chart.
5.  Enable "Algo Trading".

---
*Disclaimer: This project is for educational purposes. Trading involves risk.*
