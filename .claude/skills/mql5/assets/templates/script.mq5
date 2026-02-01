//+------------------------------------------------------------------+
//|                                                      Script.mq5    |
//|                                   Copyright 2025, Your Name Here  |
//|                                       https://www.yourwebsite.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Your Name Here"
#property link      "https://www.yourwebsite.com"
#property version   "1.00"
#property script_show_inputs

//--- Input parameters
input group "Script Settings"
input bool     InpCloseAllPositions = false;  // Close All Positions
input bool     InpShowSummary = true;         // Show Account Summary
input int      InpMagicNumber = -1;           // Magic Number (-1 = all)

//+------------------------------------------------------------------+
//| Script program start function                                     |
//+------------------------------------------------------------------+
void OnStart()
{
   Print("===========================================");
   Print("Script Started: ", TimeToString(TimeCurrent()));
   Print("===========================================");

   //--- Show account summary
   if(InpShowSummary)
      ShowAccountSummary();

   //--- Close all positions if requested
   if(InpCloseAllPositions)
      CloseAllPositions();

   Print("===========================================");
   Print("Script Completed: ", TimeToString(TimeCurrent()));
   Print("===========================================");
}

//+------------------------------------------------------------------+
//| Show account summary                                              |
//+------------------------------------------------------------------+
void ShowAccountSummary()
{
   Print("\n--- Account Summary ---");
   Print("Account: ", AccountInfoString(ACCOUNT_NAME));
   Print("Balance: ", DoubleToString(AccountInfoDouble(ACCOUNT_BALANCE), 2));
   Print("Equity: ", DoubleToString(AccountInfoDouble(ACCOUNT_EQUITY), 2));
   Print("Margin: ", DoubleToString(AccountInfoDouble(ACCOUNT_MARGIN), 2));
   Print("Free Margin: ", DoubleToString(AccountInfoDouble(ACCOUNT_MARGIN_FREE), 2));
   Print("Profit: ", DoubleToString(AccountInfoDouble(ACCOUNT_PROFIT), 2));

   //--- Count positions
   int totalPositions = PositionsTotal();
   int buyPositions = 0;
   int sellPositions = 0;

   for(int i = 0; i < totalPositions; i++)
   {
      if(PositionSelectByTicket(PositionGetTicket(i)))
      {
         ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
         if(type == POSITION_TYPE_BUY)
            buyPositions++;
         else if(type == POSITION_TYPE_SELL)
            sellPositions++;
      }
   }

   Print("\nTotal Positions: ", totalPositions);
   Print("Buy Positions: ", buyPositions);
   Print("Sell Positions: ", sellPositions);
   Print("----------------------\n");
}

//+------------------------------------------------------------------+
//| Close all positions                                               |
//+------------------------------------------------------------------+
void CloseAllPositions()
{
   Print("\n--- Closing Positions ---");

   CTrade trade;
   int closed = 0;
   int total = PositionsTotal();

   //--- Close positions from last to first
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
            Print("Closed position #", ticket);
         }
         else
         {
            Print("Error closing position #", ticket, ": ", GetLastError());
         }
      }
   }

   Print("Closed ", closed, " out of ", total, " positions");
   Print("----------------------\n");
}

//+------------------------------------------------------------------+
//| Get total profit for all positions                                |
//+------------------------------------------------------------------+
double GetTotalProfit()
{
   double totalProfit = 0;

   for(int i = 0; i < PositionsTotal(); i++)
   {
      if(PositionSelectByTicket(PositionGetTicket(i)))
      {
         totalProfit += PositionGetDouble(POSITION_PROFIT);
      }
   }

   return totalProfit;
}

//+------------------------------------------------------------------+
