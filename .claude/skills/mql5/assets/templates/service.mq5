//+------------------------------------------------------------------+
//|                                                       Service.mq5  |
//|                                   Copyright 2025, Your Name Here  |
//|                                       https://www.yourwebsite.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Your Name Here"
#property link      "https://www.yourwebsite.com"
#property version   "1.00"
#property strict

#include <Trade/Trade.mqh>

//--- Input parameters
input group "Monitoring Settings"
input int      InpCheckInterval = 1000;     // Check Interval (ms)
input bool     InpSendNotifications = false; // Send Notifications
input int      InpMagicNumber = -1;         // Magic Number (-1 = all)

input group "Protection Settings"
input double   InpMaxDrawdownPct = 20.0;    // Max Drawdown %
input double   InpMaxLossPct = 10.0;        // Max Loss %

//--- Global variables
CTrade         trade;
int            timerHandle = 0;
double         initialBalance = 0;
datetime       lastCheckTime = 0;

//+------------------------------------------------------------------+
//| Service initialization function                                    |
//+------------------------------------------------------------------+
int OnInit()
{
   //--- Validate inputs
   if(InpCheckInterval < 100)
   {
      Print("Error: Check interval too small (minimum 100ms)");
      return INIT_FAILED;
   }

   //--- Store initial balance
   initialBalance = AccountInfoDouble(ACCOUNT_BALANCE);

   //--- Create timer
   if(!EventSetMillisecondTimer(InpCheckInterval))
   {
      Print("Error: Failed to create timer");
      return INIT_FAILED;
   }

   //--- Set trade parameters
   trade.SetExpertMagicNumber(InpMagicNumber);

   Print("===========================================");
   Print("Service Started");
   Print("Check Interval: ", InpCheckInterval, " ms");
   Print("Initial Balance: ", DoubleToString(initialBalance, 2));
   Print("===========================================");

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Service deinitialization function                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   //--- Kill timer
   EventKillTimer();

   Print("===========================================");
   Print("Service Stopped");
   Print("Reason: ", reason);
   Print("Final Balance: ", DoubleToString(AccountInfoDouble(ACCOUNT_BALANCE), 2));
   Print("===========================================");
}

//+------------------------------------------------------------------+
//| Service start function                                            |
//+------------------------------------------------------------------+
void OnStart()
{
   //--- Service main loop
   while(!IsStopped())
   {
      //--- Perform periodic checks
      PerformChecks();

      //--- Sleep for check interval
      Sleep(InpCheckInterval);
   }
}

//+------------------------------------------------------------------+
//| Timer event function                                              |
//+------------------------------------------------------------------+
void OnTimer()
{
   //--- Perform checks on timer
   PerformChecks();
}

//+------------------------------------------------------------------+
//| Perform periodic checks                                           |
//+------------------------------------------------------------------+
void PerformChecks()
{
   datetime currentTime = TimeCurrent();

   //--- Avoid too frequent checks
   if(currentTime - lastCheckTime < InpCheckInterval / 1000)
      return;

   lastCheckTime = currentTime;

   //--- Check drawdown
   CheckDrawdown();

   //--- Check loss level
   CheckLossLevel();

   //--- Log status periodically (every 60 seconds)
   static datetime lastLogTime = 0;
   if(currentTime - lastLogTime >= 60)
   {
      LogStatus();
      lastLogTime = currentTime;
   }
}

//+------------------------------------------------------------------+
//| Check drawdown limit                                              |
//+------------------------------------------------------------------+
void CheckDrawdown()
{
   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);

   if(balance <= 0)
      return;

   double drawdownPct = ((balance - equity) / balance) * 100.0;

   if(drawdownPct >= InpMaxDrawdownPct)
   {
      string message = "Warning: Maximum drawdown reached! "
                      + DoubleToString(drawdownPct, 2) + "%";

      Print(message);

      if(InpSendNotifications)
         SendNotification(message);

      //--- Close all positions if critical
      if(drawdownPct >= InpMaxDrawdownPct * 1.5)
      {
         CloseAllPositions("Critical drawdown protection");
      }
   }
}

//+------------------------------------------------------------------+
//| Check loss level                                                  |
//+------------------------------------------------------------------+
void CheckLossLevel()
{
   double equity = AccountInfoDouble(ACCOUNT_EQUITY);

   if(initialBalance <= 0)
      return;

   double lossPct = ((initialBalance - equity) / initialBalance) * 100.0;

   if(lossPct >= InpMaxLossPct)
   {
      string message = "Warning: Maximum loss level reached! "
                      + DoubleToString(lossPct, 2) + "%";

      Print(message);

      if(InpSendNotifications)
         SendNotification(message);

      //--- Close all positions for protection
      CloseAllPositions("Maximum loss protection");
   }
}

//+------------------------------------------------------------------+
//| Log current status                                                |
//+------------------------------------------------------------------+
void LogStatus()
{
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   double profit = AccountInfoDouble(ACCOUNT_PROFIT);
   int positions = PositionsTotal();

   Print("Status | Balance: ", DoubleToString(balance, 2),
         " | Equity: ", DoubleToString(equity, 2),
         " | Profit: ", DoubleToString(profit, 2),
         " | Positions: ", positions);
}

//+------------------------------------------------------------------+
//| Close all positions with reason                                   |
//+------------------------------------------------------------------+
void CloseAllPositions(string reason)
{
   Print("Closing all positions: ", reason);

   int total = PositionsTotal();
   int closed = 0;

   for(int i = total - 1; i >= 0; i--)
   {
      if(PositionSelectByTicket(PositionGetTicket(i)))
      {
         ulong ticket = PositionGetInteger(POSITION_TICKET);
         int magic = PositionGetInteger(POSITION_MAGIC);

         //--- Check magic number filter
         if(InpMagicNumber != -1 && magic != InpMagicNumber)
            continue;

         //--- Close position
         if(trade.PositionClose(ticket))
         {
            closed++;
            Print("Closed position #", ticket, " (", reason, ")");
         }
         else
         {
            Print("Error closing position #", ticket, ": ", GetLastError());
         }
      }
   }

   Print("Closed ", closed, " positions");
}

//+------------------------------------------------------------------+
