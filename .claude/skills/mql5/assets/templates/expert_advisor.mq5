//+------------------------------------------------------------------+
//|                                                 ExpertAdvisor.mq5 |
//|                                   Copyright 2025, Your Name Here  |
//|                                       https://www.yourwebsite.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Your Name Here"
#property link      "https://www.yourwebsite.com"
#property version   "1.00"
#property strict

#include <Trade/Trade.mqh>

//--- Input parameters
input group "Trade Settings"
input double   InpLotSize      = 0.1;      // Lot Size
input int      InpStopLoss     = 50;       // Stop Loss (points)
input int      InpTakeProfit   = 100;      // Take Profit (points)
input int      InpMagicNumber  = 12345;    // Magic Number
input int      InpSlippage     = 3;        // Max Slippage (points)

input group "Indicator Settings"
input int      InpFastMAPeriod = 10;       // Fast MA Period
input int      InpSlowMAPeriod = 20;       // Slow MA Period
input ENUM_MA_METHOD InpMAMethod = MODE_SMA; // MA Method

input group "Trailing Stop"
input bool     InpUseTrailing = false;    // Use Trailing Stop
input int      InpTrailingStop = 30;       // Trailing Stop (points)
input int      InpTrailingStep = 10;       // Trailing Step (points)

//--- Global variables
CTrade         trade;
int            fastMAHandle;
int            slowMAHandle;
double         fastMABuffer[];
double         slowMABuffer[];
datetime       lastTradeTime = 0;

//+------------------------------------------------------------------+
//| Expert initialization function                                     |
//+------------------------------------------------------------------+
int OnInit()
{
   //--- Set trade parameters
   trade.SetExpertMagicNumber(InpMagicNumber);
   trade.SetDeviationInPoints(InpSlippage);
   trade.SetTypeFilling(ORDER_FILLING_IOC);

   //--- Validate inputs
   if(InpLotSize <= 0)
   {
      Print("Error: Invalid lot size");
      return INIT_PARAMETERS_INCORRECT;
   }

   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
   {
      Print("Error: Trading not allowed");
      return INIT_FAILED;
   }

   //--- Initialize indicators
   fastMAHandle = iMA(_Symbol, PERIOD_CURRENT, InpFastMAPeriod, 0, InpMAMethod, PRICE_CLOSE);
   slowMAHandle = iMA(_Symbol, PERIOD_CURRENT, InpSlowMAPeriod, 0, InpMAMethod, PRICE_CLOSE);

   if(fastMAHandle == INVALID_HANDLE || slowMAHandle == INVALID_HANDLE)
   {
      Print("Error: Failed to create indicator handles");
      return INIT_FAILED;
   }

   //--- Set array as series (index 0 = current bar)
   ArraySetAsSeries(fastMABuffer, true);
   ArraySetAsSeries(slowMABuffer, true);

   Print("Expert Advisor initialized successfully");
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                   |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   //--- Release indicator handles
   if(fastMAHandle != INVALID_HANDLE) IndicatorRelease(fastMAHandle);
   if(slowMAHandle != INVALID_HANDLE) IndicatorRelease(slowMAHandle);

   Print("Expert Advisor deinitialized. Reason: ", reason);
}

//+------------------------------------------------------------------+
//| Expert tick function                                               |
//+------------------------------------------------------------------+
void OnTick()
{
   //--- Check if trading is allowed
   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
   {
      static datetime lastWarning = 0;
      if(TimeCurrent() - lastWarning > 60)  // Log once per minute
      {
         Print("Warning: Trading not allowed by terminal");
         lastWarning = TimeCurrent();
      }
      return;
   }

   if(!MQLInfoInteger(MQL_TRADE_ALLOWED))
   {
      static datetime lastWarning2 = 0;
      if(TimeCurrent() - lastWarning2 > 60)
      {
         Print("Warning: Automated trading disabled for this EA");
         lastWarning2 = TimeCurrent();
      }
      return;
   }

   //--- Check if new bar
   if(!IsNewBar())
      return;

   //--- Log resource usage every hour
   static datetime lastResourceLog = 0;
   if(TimeCurrent() - lastResourceLog > 3600)
   {
      int memUsed = TerminalInfoInteger(TERMINAL_MEMORY_USED);
      Print("Resource Monitor - Memory: ", memUsed, " MB, Positions: ", PositionsTotal());
      lastResourceLog = TimeCurrent();
   }

   //--- Copy indicator values
   if(CopyBuffer(fastMAHandle, 0, 0, 3, fastMABuffer) < 0 ||
      CopyBuffer(slowMAHandle, 0, 0, 3, slowMABuffer) < 0)
   {
      int error = GetLastError();
      Print("Error: Failed to copy indicator buffers, code: ", error);
      return;
   }

   //--- Trailing stop logic
   if(InpUseTrailing)
      CheckTrailingStop();

   //--- Check for trading signals
   int signal = GetTradeSignal();
   if(signal == 1)
   {
      Print("BUY Signal detected at ", TimeToString(TimeCurrent()));
      OpenBuyPosition();
   }
   else if(signal == -1)
   {
      Print("SELL Signal detected at ", TimeToString(TimeCurrent()));
      OpenSellPosition();
   }
}

//+------------------------------------------------------------------+
//| Check if this is a new bar                                         |
//+------------------------------------------------------------------+
bool IsNewBar()
{
   datetime currentBarTime = iTime(_Symbol, PERIOD_CURRENT, 0);
   if(currentBarTime == lastTradeTime)
      return false;

   lastTradeTime = currentBarTime;
   return true;
}

//+------------------------------------------------------------------+
//| Get trade signal (1=buy, -1=sell, 0=no signal)                       |
//+------------------------------------------------------------------+
int GetTradeSignal()
{
   //--- Crossover: Fast MA crosses above Slow MA
   if(fastMABuffer[1] <= slowMABuffer[1] && fastMABuffer[0] > slowMABuffer[0])
      return 1;  // Buy signal

   //--- Crossover: Fast MA crosses below Slow MA
   if(fastMABuffer[1] >= slowMABuffer[1] && fastMABuffer[0] < slowMABuffer[0])
      return -1; // Sell signal

   return 0;  // No signal
}

//+------------------------------------------------------------------+
//| Check for buy signal (deprecated, use GetTradeSignal)              |
//+------------------------------------------------------------------+
bool IsBuySignal()
{
   return GetTradeSignal() == 1;
}

//+------------------------------------------------------------------+
//| Check for sell signal (deprecated, use GetTradeSignal)             |
//+------------------------------------------------------------------+
bool IsSellSignal()
{
   return GetTradeSignal() == -1;
}

//+------------------------------------------------------------------+
//| Open buy position                                                  |
//+------------------------------------------------------------------+
void OpenBuyPosition()
{
   //--- Check if we already have a position
   if(HasOpenPosition(POSITION_TYPE_BUY))
   {
      Print("Info: Buy position already exists, skipping");
      return;
   }

   //--- Check position count
   if(CountTotalPositions() >= 10)  // Max 10 positions total
   {
      Print("Warning: Maximum position count reached");
      return;
   }

   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double sl = NormalizeDouble(ask - InpStopLoss * _Point, _Digits);
   double tp = NormalizeDouble(ask + InpTakeProfit * _Point, _Digits);

   Print("Attempting to open BUY position: Price=", ask, " SL=", sl, " TP=", tp);

   if(trade.Buy(InpLotSize, _Symbol, ask, sl, tp, "EA Buy"))
   {
      Print("Success: Buy position #", trade.ResultOrder(), " opened at ", ask);
   }
   else
   {
      uint error = GetLastError();
      uint result = trade.ResultRetcode();
      Print("Error opening buy position. Retcode: ", result, " Description: ", trade.ResultRetcodeDescription());
      Print("Error code: ", error);

      // Log specific error handling
      if(result == TRADE_RETCODE_REQUOTE)
         Print("Action: Got requote, will retry on next tick");
      else if(result == TRADE_RETCODE_NO_MONEY)
         Print("Action: Insufficient funds, reduce lot size");
   }
}

//+------------------------------------------------------------------+
//| Open sell position                                                 |
//+------------------------------------------------------------------+
void OpenSellPosition()
{
   //--- Check if we already have a position
   if(HasOpenPosition(POSITION_TYPE_SELL))
   {
      Print("Info: Sell position already exists, skipping");
      return;
   }

   //--- Check position count
   if(CountTotalPositions() >= 10)  // Max 10 positions total
   {
      Print("Warning: Maximum position count reached");
      return;
   }

   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double sl = NormalizeDouble(bid + InpStopLoss * _Point, _Digits);
   double tp = NormalizeDouble(bid - InpTakeProfit * _Point, _Digits);

   Print("Attempting to open SELL position: Price=", bid, " SL=", sl, " TP=", tp);

   if(trade.Sell(InpLotSize, _Symbol, bid, sl, tp, "EA Sell"))
   {
      Print("Success: Sell position #", trade.ResultOrder(), " opened at ", bid);
   }
   else
   {
      uint error = GetLastError();
      uint result = trade.ResultRetcode();
      Print("Error opening sell position. Retcode: ", result, " Description: ", trade.ResultRetcodeDescription());
      Print("Error code: ", error);

      // Log specific error handling
      if(result == TRADE_RETCODE_REQUOTE)
         Print("Action: Got requote, will retry on next tick");
      else if(result == TRADE_RETCODE_NO_MONEY)
         Print("Action: Insufficient funds, reduce lot size");
   }
}

//+------------------------------------------------------------------+
//| Check if we have an open position                                  |
//+------------------------------------------------------------------+
bool HasOpenPosition(ENUM_POSITION_TYPE posType)
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      if(PositionSelectByTicket(PositionGetTicket(i)))
      {
         if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
            PositionGetInteger(POSITION_MAGIC) == InpMagicNumber &&
            PositionGetInteger(POSITION_TYPE) == posType)
         {
            return true;
         }
      }
   }
   return false;
}

//+------------------------------------------------------------------+
//| Count total positions for this EA                                   |
//+------------------------------------------------------------------+
int CountTotalPositions()
{
   int count = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      if(PositionSelectByTicket(PositionGetTicket(i)))
      {
         if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
            PositionGetInteger(POSITION_MAGIC) == InpMagicNumber)
         {
            count++;
         }
      }
   }
   return count;
}

//+------------------------------------------------------------------+
//| Trailing stop logic                                                |
//+------------------------------------------------------------------+
void CheckTrailingStop()
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      if(PositionSelectByTicket(PositionGetTicket(i)))
      {
         if(PositionGetString(POSITION_SYMBOL) != _Symbol ||
            PositionGetInteger(POSITION_MAGIC) != InpMagicNumber)
            continue;

         double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
         double currentSL = PositionGetDouble(POSITION_SL);
         ulong ticket = PositionGetInteger(POSITION_TICKET);
         ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

         if(posType == POSITION_TYPE_BUY)
         {
            double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
            double newSL = bid - InpTrailingStop * _Point;

            if(newSL > currentSL + InpTrailingStep * _Point && newSL > openPrice)
            {
               if(trade.PositionModify(ticket, newSL, PositionGetDouble(POSITION_TP)))
                  Print("Trailing stop updated for buy position #", ticket);
            }
         }
         else if(posType == POSITION_TYPE_SELL)
         {
            double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
            double newSL = ask + InpTrailingStop * _Point;

            if((currentSL == 0 || newSL < currentSL - InpTrailingStep * _Point) && newSL < openPrice)
            {
               if(trade.PositionModify(ticket, newSL, PositionGetDouble(POSITION_TP)))
                  Print("Trailing stop updated for sell position #", ticket);
            }
         }
      }
   }
}
//+------------------------------------------------------------------+
