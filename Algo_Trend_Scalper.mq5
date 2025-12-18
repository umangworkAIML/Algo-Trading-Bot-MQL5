//+------------------------------------------------------------------+
//|                                     Algo-Trading-Bot-MQL5.mq5    |
//|                                     Copyright 2025, Umang Khavda |
//|                             https://github.com/umangworkAIML     |
//+------------------------------------------------------------------+
#property copyright "Umang Khavda"
#property link      "https://github.com/umangworkAIML"
#property version   "1.00"

// Library include karna zaroori hai trade lagane ke liye
#include <Trade\Trade.mqh>

// Trade object create karte hain
CTrade trade;

// Indicator Handles (Pointers)
int handleFastMA;
int handleSlowMA;

// Input Settings (Optimized for EURUSD M15)
input int FastMA_Period = 60;   // Fast Moving Average (Optimized)
input int SlowMA_Period = 110;  // Slow Moving Average (Optimized)
input double LotSize = 0.1;     // Trade Size
input int StopLoss_Pips = 50;   // Stop Loss (Standard Pips)
input int TakeProfit_Pips = 100; // Take Profit (Standard Pips)

// Arrays data store karne ke liye
double BufferFast[];
double BufferSlow[];

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   // 1. Moving Average Indicators set karte hain
   handleFastMA = iMA(_Symbol, _Period, FastMA_Period, 0, MODE_SMA, PRICE_CLOSE);
   handleSlowMA = iMA(_Symbol, _Period, SlowMA_Period, 0, MODE_SMA, PRICE_CLOSE);

   // Agar indicator load nahi hua to error batao
   if(handleFastMA == INVALID_HANDLE || handleSlowMA == INVALID_HANDLE)
     {
      Print("Error creating MA handles");
      return(INIT_FAILED);
     }

   // 2. Arrays ko reverse order me set karte hain (0 = Current Candle)
   ArraySetAsSeries(BufferFast, true);
   ArraySetAsSeries(BufferSlow, true);

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   // Har tick par check nahi karenge, sirf jab nayi candle bane (New Bar)
   if(!IsNewBar()) return;

   // Data copy karte hain indicators se
   if(CopyBuffer(handleFastMA, 0, 0, 3, BufferFast) < 0 || CopyBuffer(handleSlowMA, 0, 0, 3, BufferSlow) < 0)
     {
      return; // Data nahi mila to wait karo
     }

   // Current Price lene ke liye
   double Ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double Bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);

   // --- STRATEGY LOGIC ---
   // Index 1 = Pichli closed candle (Confirm signal ke liye)
   // Index 2 = Usse pehle wali candle

   // BUY LOGIC: Fast MA neeche se upar cross kare Slow MA ko
   bool BuySignal = (BufferFast[2] < BufferSlow[2]) && (BufferFast[1] > BufferSlow[1]);

   // SELL LOGIC: Fast MA upar se neeche cross kare Slow MA ko
   bool SellSignal = (BufferFast[2] > BufferSlow[2]) && (BufferFast[1] < BufferSlow[1]);

   // --- EXECUTION ---
   
   // Agar Buy Signal hai aur koi open trade nahi hai
   if(BuySignal && PositionsTotal() == 0)
     {
      // Pips ko Points me convert karna (Broker ke hisab se)
      double sl = Bid - StopLoss_Pips * _Point * 10;
      double tp = Ask + TakeProfit_Pips * _Point * 10;
      
      trade.Buy(LotSize, _Symbol, Ask, sl, tp, "Golden Cross Buy");
     }

   // Agar Sell Signal hai aur koi open trade nahi hai
   if(SellSignal && PositionsTotal() == 0)
     {
      double sl = Ask + StopLoss_Pips * _Point * 10;
      double tp = Bid - TakeProfit_Pips * _Point * 10;
      
      trade.Sell(LotSize, _Symbol, Bid, sl, tp, "Golden Cross Sell");
     }
  }

//+------------------------------------------------------------------+
//| Helper: Check for New Bar (Taaki ek candle pe 10 trade na lage)  |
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