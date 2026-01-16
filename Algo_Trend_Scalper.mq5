//+------------------------------------------------------------------+
//|                                     Algo_Trend_Scalper.mq5       |
//|                                     Copyright 2026, Umang Khavda |
//|                             https://github.com/umangworkAIML     |
//+------------------------------------------------------------------+
#property copyright "Umang Khavda"
#property link      "https://github.com/umangworkAIML"
#property version   "1.00"

// Include Trade Library for execution
#include <Trade\Trade.mqh>

// Create Trade Object
CTrade trade;

// Indicator Handles
int handleFastMA;
int handleSlowMA;

// Input Parameters (Optimized for EURUSD M15)
input int FastMA_Period = 60;   // Fast Moving Average Period
input int SlowMA_Period = 110;  // Slow Moving Average Period
input double LotSize = 0.1;     // Trading Lot Size
input int StopLoss_Pips = 50;   // Stop Loss in Standard Pips
input int TakeProfit_Pips = 100; // Take Profit in Standard Pips

// Buffers to store indicator data
double BufferFast[];
double BufferSlow[];

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   // 1. Initialize Moving Average Indicators
   handleFastMA = iMA(_Symbol, _Period, FastMA_Period, 0, MODE_SMA, PRICE_CLOSE);
   handleSlowMA = iMA(_Symbol, _Period, SlowMA_Period, 0, MODE_SMA, PRICE_CLOSE);

   // Validate Indicator Handles
   if(handleFastMA == INVALID_HANDLE || handleSlowMA == INVALID_HANDLE)
     {
      Print("Error creating MA handles");
      return(INIT_FAILED);
     }

   // 2. Set arrays as series (Index 0 = Current Candle)
   ArraySetAsSeries(BufferFast, true);
   ArraySetAsSeries(BufferSlow, true);

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   // Execution allowed only on a New Bar (prevents multiple trades per candle)
   if(!IsNewBar()) return;

   // Copy data from indicators to buffers
   if(CopyBuffer(handleFastMA, 0, 0, 3, BufferFast) < 0 || CopyBuffer(handleSlowMA, 0, 0, 3, BufferSlow) < 0)
     {
      return; // Return if data is not yet available
     }

   // Get current market prices
   double Ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double Bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);

   // --- STRATEGY LOGIC ---
   // Index 1 = Previous closed candle (Confirmed Signal)
   // Index 2 = Candle before the previous one

   // BUY LOGIC: Fast MA crosses ABOVE Slow MA
   bool BuySignal = (BufferFast[2] < BufferSlow[2]) && (BufferFast[1] > BufferSlow[1]);

   // SELL LOGIC: Fast MA crosses BELOW Slow MA
   bool SellSignal = (BufferFast[2] > BufferSlow[2]) && (BufferFast[1] < BufferSlow[1]);

   // --- EXECUTION ---
   
   // Execute Buy Trade if signal exists and no positions are open
   if(BuySignal && PositionsTotal() == 0)
     {
      // Convert Pips to Points for Broker compatibility
      double sl = Bid - StopLoss_Pips * _Point * 10;
      double tp = Ask + TakeProfit_Pips * _Point * 10;
      
      trade.Buy(LotSize, _Symbol, Ask, sl, tp, "Golden Cross Buy");
     }

   // Execute Sell Trade if signal exists and no positions are open
   if(SellSignal && PositionsTotal() == 0)
     {
      double sl = Ask + StopLoss_Pips * _Point * 10;
      double tp = Bid - TakeProfit_Pips * _Point * 10;
      
      trade.Sell(LotSize, _Symbol, Bid, sl, tp, "Golden Cross Sell");
     }
  }

//+------------------------------------------------------------------+
//| Helper: Check for New Bar to limit execution to once per candle  |
//+------------------------------------------------------------------+
bool IsNewBar()
  {
   static datetime last_time = 0;
   datetime current_time = iTime(_Symbol, _Period, 0);
   if(last_time != current_time)
     {
      last_time = current_time;
      return true;
     }
   return false;
  }
//+------------------------------------------------------------------+

