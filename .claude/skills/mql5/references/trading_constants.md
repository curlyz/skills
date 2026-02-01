# Trading Constants

**Source:** https://www.mql5.com/en/docs/constants/tradingconstants
**Last Updated:** 2025-02-01
**Priority:** P3 (Enhancement)
**Category:** Constants

---

## Table of Contents

1. [Overview](#overview)
2. [History Database Properties](#history-database-properties)
3. [Order Properties](#order-properties)
4. [Position Properties](#position-properties)
5. [Deal Properties](#deal-properties)
6. [Trade Operation Types](#trade-operation-types)
7. [Trade Transaction Types](#trade-transaction-types)
8. [Trade Orders in DOM](#trade-orders-in-dom)
9. [Signal Properties](#signal-properties)
10. [Usage Examples](#usage-examples)
11. [See Also](#see-also)

---

## Overview

Trading constants in MQL5 are used for programming trading strategies and include various categories:

- **History Database Properties** - General information about trading instruments
- **Order Properties** - Properties for accessing and modifying trade orders
- **Position Properties** - Properties for managing open positions
- **Deal Properties** - Properties for accessing trade deals
- **Trade Operation Types** - Different types of trading operations
- **Trade Transaction Types** - Types of trade transactions
- **Trade Orders in DOM** - Order book and market depth orders
- **Signal Properties** - Properties for trading signals

These constants work with structures like `MqlTradeRequest`, `MqlTradeResult`, `MqlTradeHistory`, `MqlTradeTransaction`, and `MqlBookInfo`.

---

## History Database Properties

### ENUM_SERIES_INFO_INTEGER

Properties for retrieving historical information about symbols:

| Constant | Description |
|----------|-------------|
| SERIES_BARS | Number of bars in the history of the current symbol |
| SERIES_BARS_HIGH | Highest value of the High price for the specified symbol |
| SERIES_BARS_LOW | Lowest value of the Low price for the specified symbol |
| SERIES_CLOSE | Close price for the specified symbol |
| SERIES_HIGH | High price for the specified symbol |
| SERIES_LOW | Low price for the specified symbol |
| SERIES_OPEN | Open price for the specified symbol |
| SERIES_VOLUME | Volume for the specified symbol |
| SERIES_VOLUME_TICK | Tick volume for the specified symbol |
| SERIES_VOLUME_REAL | Real volume for the specified symbol |
| SERIES_SPREAD | Spread for the specified symbol |
| SERIES_TICK_VOLUME | Tick volume for the specified symbol |
| SERIES_REAL_VOLUME | Real volume for the specified symbol |
| SERIES_TIME | Time for the specified symbol |

### History Database Examples

```mql5
// Get historical data information
void GetHistoryInfo()
{
   // Get number of bars in history
   int bars = Bars(_Symbol, PERIOD_H1);
   Print("Bars in H1 history: ", bars);

   // Get highest high and lowest low
   double high = High[iHighest(_Symbol, PERIOD_H1, MODE_HIGH, bars, 0)];
   double low = Low[iLowest(_Symbol, PERIOD_H1, MODE_LOW, bars, 0)];
   Print("High: ", high, ", Low: ", low);

   // Get spread
   int spread = (int)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   Print("Current spread: ", spread);
}

// Check if enough history is available
bool HasEnoughHistory(int requiredBars = 100)
{
   int availableBars = Bars(_Symbol, PERIOD_H1);
   return availableBars >= requiredBars;
}
```

---

## Order Properties

### ENUM_ORDER_PROPERTY

Properties for accessing trade order information:

| Constant | Description |
|----------|-------------|
| ORDER_TICKET | Order ticket number |
| ORDER_TIME_SETUP | Time when the order was placed |
| ORDER_TIME_EXPIRATION | Order expiration time |
| ORDER_TYPE | Order type |
| ORDER_STATE | Order execution state |
| ORDER_TIME_DONE | Time when the order was executed |
| ORDER_TIME_DONE_MSC | Time when the order was executed in milliseconds |
| ORDER_FILLED | Order volume executed |
| ORDER_VOLUME_INITIAL | Initial order volume |
| ORDER_VOLUME_CURRENT | Current order volume |
| ORDER_PRICE_OPEN | Opening price |
| ORDER_PRICE_STOP | Stop loss level |
| ORDER_PRICE_TAKE | Take profit level |
| ORDER_SL | Stop loss level in points |
| ORDER_TP | Take profit level in points |
| ORDER_PROFIT | Current profit |
| ORDER_COMMISSION | Commission amount |
| ORDER_SWAP | Swap amount |
| ORDER_FEE | Fee amount |
| ORDER_COMMENT | Order comment |
| ORDER_MAGIC | Expert Advisor magic number |
| ORDER_SYMBOL | Trading symbol |
| ORDER_VOLUME | Order volume |
| ORDER_PRICE | Order price |
| ORDER_MARGIN | Required margin |

### Order Property Examples

```mql5
// Get order information
void GetOrderInfo(long ticket)
{
   // Create request structure
   MqlTradeRequest request = {};
   MqlTradeResult result = {};

   request.action = TRADE_ACTION_ORDER_GET;
   request.order = ticket;

   // Get order information
   bool success = OrderGet(request, result);

   if(success)
   {
      Print("Order Ticket: ", result.order);
      Print("Order Type: ", EnumToString((ENUM_ORDER_TYPE)result.type));
      Print("Order State: ", EnumToString((ENUM_ORDER_STATE)result.state));
      Print("Symbol: ", result.symbol);
      Print("Volume: ", result.volume);
      Print("Open Price: ", result.price);
      Print("SL: ", result.sl);
      Print("TP: ", result.tp);
      Print("Time: ", TimeToString(result.time_setup));
      Print("Comment: ", result.comment);
      Print("Magic: ", result.magic);
   }
   else
   {
      Print("Failed to get order info: ", GetLastError());
   }
}

// Check if order is pending
bool IsOrderPending(long ticket)
{
   if(OrderSelect(ticket, SELECT_BY_TICKET))
   {
      return OrderGetInteger(ORDER_STATE) == ORDER_STATE_PENDING;
   }
   return false;
}

// Get order profit
double GetOrderProfit(long ticket)
{
   if(OrderSelect(ticket, SELECT_BY_TICKET))
   {
      double profit = OrderGetDouble(ORDER_PROFIT);
      double commission = OrderGetDouble(ORDER_COMMISSION);
      double swap = OrderGetDouble(ORDER_SWAP);
      return profit + commission + swap;
   }
   return 0.0;
}
```

### Order Management Example

```mql5
// Modify stop loss and take profit
bool ModifyOrderStops(long ticket, double newSL, double newTP)
{
   MqlTradeRequest request = {};
   MqlTradeResult result = {};

   request.action = TRADE_ACTION_SLTP;
   request.order = ticket;
   request.sl = newSL;
   request.tp = newTP;

   bool success = OrderSend(request, result);

   if(success)
   {
      Print("Order modified successfully. Ticket: ", result.order);
      return true;
   }
   else
   {
      Print("Failed to modify order: ", GetLastError());
      return false;
   }
}
```

---

## Position Properties

### ENUM_POSITION_PROPERTY

Properties for accessing position information:

| Constant | Description |
|----------|-------------|
| POSITION_TICKET | Position ticket number |
| POSITION_TIME | Position opening time |
| POSITION_TIME_EXPIRATION | Position expiration time |
| POSITION_TYPE | Position type (buy or sell) |
| POSITION_STATE | Position state |
| POSITION_TIME_MSC | Position opening time in milliseconds |
| POSITION_TIME_UPDATE | Position update time |
| POSITION_TIME_UPDATE_MSC | Position update time in milliseconds |
| POSITION_PRICE_OPEN | Opening price |
| POSITION_PRICE_CLOSE | Current close price |
| POSITION_SL | Stop loss level |
| POSITION_TP | Take profit level |
| POSITION_PRICE_SL | Stop loss price level |
| POSITION_PRICE_TP | Take profit price level |
| POSITION_PROFIT | Current profit |
| POSITION_COMMISSION | Commission amount |
| POSITION_SWAP | Swap amount |
| POSITION_VOLUME | Position volume |
| POSITION_MAGIC | Expert Advisor magic number |
| POSITION_COMMENT | Position comment |
| POSITION_SYMBOL | Trading symbol |
| POSITION_IDENTIFIER | Position identifier |
| POSITION_EXT_ID | External position ID |
| POSITION_BY_ID | Position by ID |

### Position Property Examples

```mql5
// Get current position information
void GetPositionInfo(string symbol)
{
   MqlTradeRequest request = {};
   MqlTradeResult result = {};

   request.action = TRADE_ACTION_POSITION_GET;
   request.symbol = symbol;

   bool success = PositionGet(request, result);

   if(success)
   {
      Print("Position Ticket: ", result.position);
      Print("Symbol: ", result.symbol);
      Print("Type: ", EnumToString((ENUM_POSITION_TYPE)result.type));
      Print("Volume: ", result.volume);
      Print("Open Price: ", result.price);
      Print("Current Price: ", result.price_current);
      Print("Profit: ", result.profit);
      Print("Swap: ", result.swap);
      Print("Margin: ", result.margin);
      Print("Open Time: ", TimeToString(result.time));

      double unrealizedProfit = result.profit;
      Print("Unrealized Profit: ", unrealizedProfit);
   }
   else
   {
      Print("No open position for ", symbol);
   }
}

// Check if position exists
bool PositionExists(string symbol)
{
   return PositionSelect(symbol);
}

// Get total profit for all positions
double GetTotalProfit()
{
   double totalProfit = 0.0;
   int totalPositions = PositionsTotal();

   for(int i = 0; i < totalPositions; i++)
   {
      long ticket = PositionGetTicket(i);
      if(ticket != 0)
      {
         totalProfit += PositionGetDouble(POSITION_PROFIT);
      }
   }

   return totalProfit;
}

// Close all positions
bool CloseAllPositions()
{
   int totalPositions = PositionsTotal();
   bool success = true;

   for(int i = totalPositions - 1; i >= 0; i--)
   {
      long ticket = PositionGetTicket(i);
      if(ticket != 0)
      {
         MqlTradeRequest request = {};
         MqlTradeResult result = {};

         request.action = TRADE_ACTION_DEAL;
         request.position = ticket;
         request.volume = PositionGetDouble(POSITION_VOLUME);

         if(request.volume > 0)
         {
            bool tradeSuccess = OrderSend(request, result);
            if(!tradeSuccess)
            {
               Print("Failed to close position ", ticket);
               success = false;
            }
         }
      }
   }

   return success;
}
```

---

## Deal Properties

### ENUM_DEAL_PROPERTY

Properties for accessing deal information:

| Constant | Description |
|----------|-------------|
| DEAL_TICKET | Deal ticket number |
| DEAL_TIME | Deal execution time |
| DEAL_TIME_MSC | Deal execution time in milliseconds |
| DEAL_TYPE | Deal type |
| DEAL_ENTRY | Deal entry type |
| DEAL_MAGIC | Expert Advisor magic number |
| DEAL_REASON | Deal reason |
| DEAL_ORDER | Related order ticket |
| DEAL_POSITION | Related position ticket |
| DEAL_SYMBOL | Trading symbol |
| DEAL_VOLUME | Deal volume |
| DEAL_PRICE | Deal price |
| DEAL_COMMISSION | Commission amount |
| DEAL_SWAP | Swap amount |
| DEAL_PROFIT | Deal profit |
| DEAL_FEE | Fee amount |
| DEAL_SL | Stop loss level |
| DEAL_TP | Take profit level |

### Deal Property Examples

```mql5
// Get deal information
void GetDealInfo(long ticket)
{
   MqlTradeRequest request = {};
   MqlTradeResult result = {};

   request.action = TRADE_ACTION_DEAL_GET;
   request.order = ticket;

   bool success = DealGet(request, result);

   if(success)
   {
      Print("Deal Ticket: ", result.deal);
      Print("Deal Type: ", EnumToString((ENUM_DEAL_TYPE)result.type));
      Print("Symbol: ", result.symbol);
      Print("Volume: ", result.volume);
      Print("Price: ", result.price);
      Print("Profit: ", result.profit);
      Print("Commission: ", result.commission);
      Print("Swap: ", result.swap);
      Print("Time: ", TimeToString(result.time));
   }
   else
   {
      Print("Failed to get deal info: ", GetLastError());
   }
}

// Get deal history
void GetDealHistory(string symbol, datetime from, datetime to)
{
   MqlTradeHistory history;

   for(int i = 0; i < HistoryDealTotal(); i++)
   {
      if(HistoryDealGet(i, history))
      {
         if(history.symbol == symbol &&
            history.time >= from &&
            history.time <= to)
         {
            Print("Deal ", history.deal, ": ",
                  history.volume, " ", symbol, " at ",
                  history.price, " Profit: ", history.profit);
         }
      }
   }
}

// Calculate total volume traded
double GetTotalVolumeTraded(string symbol, int days = 7)
{
   datetime from = TimeCurrent() - (days * 86400);
   double totalVolume = 0.0;

   for(int i = 0; i < HistoryDealTotal(); i++)
   {
      MqlTradeHistory history;
      if(HistoryDealGet(i, history))
      {
         if(history.symbol == symbol && history.time >= from)
         {
            totalVolume += history.volume;
         }
      }
   }

   return totalVolume;
}
```

---

## Trade Operation Types

### ENUM_TRADE_REQUEST_ACTIONS

Types of trading operations available in MQL5:

| Constant | Value | Description |
|----------|-------|-------------|
| TRADE_ACTION_PENDING | 0 | Place a pending order |
| TRADE_ACTION_DEAL | 1 | Execute a deal |
| TRADE_ACTION_SLTP | 2 | Modify stop loss and take profit |
| TRADE_ACTION_MODIFY | 3 | Modify a pending order |
| TRADE_ACTION_REMOVE | 4 | Remove a pending order |
| TRADE_ACTION_CLOSE_BY | 5 | Close position by opposite position |
| TRADE_ACTION_REMOVE_CANCEL | 6 | Remove all pending orders of a specified symbol |

### Trade Operation Examples

```mql5
// Place different types of orders
bool PlacePendingOrder(ENUM_ORDER_TYPE orderType, double volume, double price)
{
   MqlTradeRequest request = {};
   MqlTradeResult result = {};

   request.action = TRADE_ACTION_PENDING;
   request.symbol = _Symbol;
   request.volume = volume;
   request.type = orderType;
   request.price = price;
   request.sl = price - (point * 100); // SL 100 pips below
   request.tp = price + (point * 200); // TP 200 pips above
   request.deviation = 10;
   request.magic = 12345;
   request.comment = "Pending Order";
   request.type_time = ORDER_TIME_GTC;
   request.type_filling = ORDER_FILLING_RETURN;

   bool success = OrderSend(request, result);

   if(success)
   {
      Print("Pending order placed. Ticket: ", result.order);
      return true;
   }
   else
   {
      Print("Failed to place order: ", GetLastError());
      return false;
   }
}

// Execute market order
bool PlaceMarketOrder(ENUM_POSITION_TYPE positionType, double volume)
{
   MqlTradeRequest request = {};
   MqlTradeResult result = {};

   request.action = TRADE_ACTION_DEAL;
   request.symbol = _Symbol;
   request.volume = volume;
   request.type = (positionType == POSITION_TYPE_BUY) ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   request.price = SymbolInfoDouble(_Symbol, positionType == POSITION_TYPE_BUY ? SYMBOL_ASK : SYMBOL_BID);
   request.deviation = 10;
   request.magic = 12345;
   request.comment = "Market Order";

   bool success = OrderSend(request, result);

   if(success)
   {
      Print("Market order executed. Ticket: ", result.order);
      return true;
   }
   else
   {
      Print("Failed to execute market order: ", GetLastError());
      return false;
   }
}

// Modify existing order
bool ModifyOrder(long ticket, double newPrice, double newSL, double newTP)
{
   MqlTradeRequest request = {};
   MqlTradeResult result = {};

   request.action = TRADE_ACTION_MODIFY;
   request.order = ticket;
   request.price = newPrice;
   request.sl = newSL;
   request.tp = newTP;
   request.deviation = 10;

   bool success = OrderSend(request, result);

   if(success)
   {
      Print("Order modified successfully. Ticket: ", result.order);
      return true;
   }
   else
   {
      Print("Failed to modify order: ", GetLastError());
      return false;
   }
}
```

---

## Trade Transaction Types

### ENUM_TRADE_TRANSACTION_TYPE

Types of trade transactions:

| Constant | Value | Description |
|----------|-------|-------------|
| TRADE_TRANSACTION_DEAL_ADD | 0 | Deal added |
| TRADE_TRANSACTION_DEAL_UPDATE | 1 | Deal updated |
| TRADE_TRANSACTION_DEAL_DELETE | 2 | Deal deleted |
| TRADE_TRANSACTION_DEAL_ADD | 3 | Deal added (alternative) |
| TRADE_TRANSACTION_POSITION_ADD | 4 | Position added |
| TRADE_TRANSACTION_POSITION_UPDATE | 5 | Position updated |
| TRADE_TRANSACTION_POSITION_DELETE | 6 | Position deleted |

### Transaction Examples

```mql5
// Handle trade transactions
void OnTradeTransaction(const MqlTradeTransaction& trans,
                       const MqlTradeRequest& request,
                       const MqlTradeResult& result)
{
   switch(trans.type)
   {
      case TRADE_TRANSACTION_DEAL_ADD:
         Print("Deal added: ", trans.deal);
         // Update trade history or statistics
         break;

      case TRADE_TRANSACTION_POSITION_ADD:
         Print("Position added: ", trans.position);
         // Update position tracking
         break;

      case TRADE_TRANSACTION_POSITION_UPDATE:
         Print("Position updated: ", trans.position);
         // Check for SL/TP hits
         CheckPositionUpdate(trans.position);
         break;

      case TRADE_TRANSACTION_POSITION_DELETE:
         Print("Position closed: ", trans.position);
         // Update account statistics
         UpdateAccountStats();
         break;
   }
}

// Check position updates
void CheckPositionUpdate(long ticket)
{
   if(PositionSelect(ticket))
   {
      double sl = PositionGetDouble(POSITION_SL);
      double tp = PositionGetDouble(POSITION_TP);
      double currentPrice = SymbolInfoDouble(PositionGetString(POSITION_SYMBOL), SYMBOL_BID);

      if(sl > 0 && currentPrice <= sl)
      {
         Print("Stop loss hit for position ", ticket);
      }

      if(tp > 0 && currentPrice >= tp)
      {
         Print("Take profit hit for position ", ticket);
      }
   }
}
```

---

## Trade Orders in DOM

### ENUM_BOOK_TYPE

Types of orders in the Depth of Market (DOM):

| Constant | Value | Description |
|----------|-------|-------------|
| BOOK_TYPE_BUY | 0 | Buy orders in DOM |
| BOOK_TYPE_SELL | 1 | Sell orders in DOM |

### DOM Examples

```mql5
// Get DOM information
void GetDOMInformation()
{
   MqlBookInfo bookInfo[];
   int totalLevels = MarketBookGet(_Symbol, bookInfo);

   if(totalLevels > 0)
   {
      Print("=== Depth of Market for ", _Symbol, " ===");

      // Display buy orders
      Print("Buy Orders:");
      for(int i = 0; i < MathMin(5, totalLevels); i++)
      {
         if(bookInfo[i].type == BOOK_TYPE_BUY)
         {
            Print("  Price: ", bookInfo[i].price,
                  " Volume: ", bookInfo[i].volume);
         }
      }

      // Display sell orders
      Print("Sell Orders:");
      for(int i = 0; i < MathMin(5, totalLevels); i++)
      {
         if(bookInfo[i].type == BOOK_TYPE_SELL)
         {
            Print("  Price: ", bookInfo[i].price,
                  " Volume: ", bookInfo[i].volume);
         }
      }
   }
}

// Check DOM spread
int GetDOMSpread()
{
   MqlBookInfo bookInfo[];
   int totalLevels = MarketBookGet(_Symbol, bookInfo);

   if(totalLevels >= 2)
   {
      double bestBuy = 0.0;
      double bestSell = 0.0;

      for(int i = 0; i < totalLevels; i++)
      {
         if(bookInfo[i].type == BOOK_TYPE_BUY && bestBuy == 0.0)
            bestBuy = bookInfo[i].price;

         if(bookInfo[i].type == BOOK_TYPE_SELL && bestSell == 0.0)
            bestSell = bookInfo[i].price;
      }

      if(bestBuy > 0 && bestSell > 0)
      {
         return (int)((bestSell - bestBuy) / SymbolInfoDouble(_Symbol, SYMBOL_POINT));
      }
   }

   return SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
}

// Find volume imbalance in DOM
double FindVolumeImbalance()
{
   MqlBookInfo bookInfo[];
   int totalLevels = MarketBookGet(_Symbol, bookInfo);

   double buyVolume = 0.0;
   double sellVolume = 0.0;
   int levels = MathMin(10, totalLevels);

   for(int i = 0; i < levels; i++)
   {
      if(bookInfo[i].type == BOOK_TYPE_BUY)
      {
         buyVolume += bookInfo[i].volume;
      }
      else if(bookInfo[i].type == BOOK_TYPE_SELL)
      {
         sellVolume += bookInfo[i].volume;
      }
   }

   return (buyVolume - sellVolume) / (buyVolume + sellVolume);
}
```

---

## Signal Properties

### Signal Properties

Properties for trading signals:

| Property | Description |
|----------|-------------|
| SIGNAL_NAME | Signal name |
| SIGNAL_LOGIN | Signal provider login |
| SIGNAL_PROVIDER | Signal provider name |
| SIGNAL_SUBSCRIBERS | Number of subscribers |
| SIGNAL_PRICE | Signal price |
| SIGNAL_CURRENCY | Signal currency |
| SYMBOL | Trading symbol |
| TIMEFRAME | Timeframe |
| DIRECTION | Trade direction |
| COMMAND | Trade command |
| TYPE | Order type |
| PRICE_OPEN | Opening price |
| PRICE_CURRENT | Current price |
| PRICE_STOP | Stop loss price |
| PRICE_PROFIT | Take profit price |
| VOLUME | Order volume |
| DEVIATION | Deviation |
| MAGIC | Magic number |
| COMMENT | Order comment |

### Signal Examples

```mql5
// Signal management structure
struct SignalInfo
{
   string name;
   string provider;
   long login;
   int subscribers;
   double price;
   string currency;
   string symbol;
   ENUM_TIMEFRAMES timeframe;
   int direction;
   string command;
   double volume;
};

// Check signal viability
bool IsSignalViable(SignalInfo& signal)
{
   // Check symbol availability
   if(!SymbolInfoInteger(signal.symbol, SYMBOL_TRADE_MODE))
   {
      Print("Symbol ", signal.symbol, " is not available for trading");
      return false;
   }

   // Check timeframe
   if(!TimeframeAvailable(signal.timeframe))
   {
      Print("Timeframe not available");
      return false;
   }

   // Check volume limits
   double minLot = SymbolInfoDouble(signal.symbol, SYMBOL_VOLUME_MIN);
   double maxLot = SymbolInfoDouble(signal.symbol, SYMBOL_VOLUME_MAX);

   if(signal.volume < minLot || signal.volume > maxLot)
   {
      Print("Volume ", signal.volume, " is out of range [", minLot, ",", maxLot, "]");
      return false;
   }

   // Check spread
   int spread = SymbolInfoInteger(signal.symbol, SYMBOL_SPREAD);
   if(spread > 50) // Maximum spread
   {
      Print("Spread ", spread, " is too high");
      return false;
   }

   return true;
}

// Execute signal trade
bool ExecuteSignalTrade(SignalInfo& signal)
{
   if(!IsSignalViable(signal))
   {
      return false;
   }

   MqlTradeRequest request = {};
   MqlTradeResult result = {};

   request.action = TRADE_ACTION_DEAL;
   request.symbol = signal.symbol;
   request.volume = signal.volume;

   // Determine order type based on direction
   if(signal.direction == 1) // Buy
   {
      request.type = ORDER_TYPE_BUY;
      request.price = SymbolInfoDouble(signal.symbol, SYMBOL_ASK);
   }
   else if(signal.direction == -1) // Sell
   {
      request.type = ORDER_TYPE_SELL;
      request.price = SymbolInfoDouble(signal.symbol, SYMBOL_BID);
   }
   else
   {
      Print("Invalid signal direction: ", signal.direction);
      return false;
   }

   request.sl = signal.price_stop;
   request.tp = signal.price_profit;
   request.deviation = 10;
   request.magic = 12345;
   request.comment = "Signal trade: " + signal.name;

   bool success = OrderSend(request, result);

   if(success)
   {
      Print("Signal trade executed. Ticket: ", result.order);
      return true;
   }
   else
   {
      Print("Failed to execute signal trade: ", GetLastError());
      return false;
   }
}
```

---

## Usage Examples

### Example 1: Complete Trading Strategy

```mql5
// Simple trend following strategy
void ExecuteTrendFollowingStrategy()
{
   double currentPrice = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double ma50 = iMA(_Symbol, PERIOD_H4, 50, 0, MODE_SMA, PRICE_CLOSE, 0);
   double ma200 = iMA(_Symbol, PERIOD_D1, 200, 0, MODE_SMA, PRICE_CLOSE, 0);

   // Check trend alignment
   bool uptrend = (ma50 > ma200 && currentPrice > ma50);
   bool downtrend = (ma50 < ma200 && currentPrice < ma50);

   if(uptrend)
   {
      // Place buy order
      PlaceMarketOrder(POSITION_TYPE_BUY, 0.1);
   }
   else if(downtrend)
   {
      // Place sell order
      PlaceMarketOrder(POSITION_TYPE_SELL, 0.1);
   }
}

// Risk management
double CalculateLotSize(double accountRiskPercent, double stopDistance)
{
   double accountBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   double riskAmount = accountBalance * (accountRiskPercent / 100.0);
   double lotSize = riskAmount / (stopDistance * SymbolInfoDouble(_Symbol, SYMBOL_POINT));

   // Check lot limits
   double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double stepLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);

   lotSize = MathMax(MathMin(lotSize, maxLot), minLot);
   lotSize = MathRound(lotSize / stepLot) * stepLot;

   return lotSize;
}
```

### Example 2: Position Management

```mql5
// Trailing stop implementation
void TrailingStop(int trailingPoints, int minDistance)
{
   int totalPositions = PositionsTotal();

   for(int i = 0; i < totalPositions; i++)
   {
      long ticket = PositionGetTicket(i);
      if(ticket != 0)
      {
         // PositionSelect(ticket);

         ENUM_POSITION_TYPE type = PositionGetInteger(POSITION_TYPE);
         double currentPrice = SymbolInfoDouble(PositionGetString(POSITION_SYMBOL),
                                              type == POSITION_TYPE_BUY ? SYMBOL_BID : SYMBOL_ASK);
         double currentSL = PositionGetDouble(POSITION_SL);

         double newSL;
         if(type == POSITION_TYPE_BUY)
         {
            newSL = currentPrice - (trailingPoints * SymbolInfoDouble(_Symbol, SYMBOL_POINT));
         }
         else
         {
            newSL = currentPrice + (trailingPoints * SymbolInfoDouble(_Symbol, SYMBOL_POINT));
         }

         // Check minimum distance
         double distance = type == POSITION_TYPE_BUY ?
                          currentPrice - currentSL :
                          currentSL - currentPrice;

         if(newSL > currentSL || currentSL == 0)
         {
            if(distance > minDistance * SymbolInfoDouble(_Symbol, SYMBOL_POINT))
            {
               ModifyOrderStops(ticket, newSL, PositionGetDouble(POSITION_TP));
            }
         }
      }
   }
}
```

### Example 3: Order Book Analysis

```mql5
// Analyze order book for imbalances
void AnalyzeOrderBookImbalance()
{
   MqlBookInfo bookInfo[];
   int totalLevels = MarketBookGet(_Symbol, bookInfo);

   if(totalLevels == 0) return;

   double buyVolume = 0.0;
   double sellVolume = 0.0;
   double maxBuyPrice = 0.0;
   double minSellPrice = 0.0;

   // Analyze first 10 levels
   int levels = MathMin(10, totalLevels);
   for(int i = 0; i < levels; i++)
   {
      if(bookInfo[i].type == BOOK_TYPE_BUY)
      {
         buyVolume += bookInfo[i].volume;
         if(bookInfo[i].price > maxBuyPrice)
            maxBuyPrice = bookInfo[i].price;
      }
      else if(bookInfo[i].type == BOOK_TYPE_SELL)
      {
         sellVolume += bookInfo[i].volume;
         if(minSellPrice == 0 || bookInfo[i].price < minSellPrice)
            minSellPrice = bookInfo[i].price;
      }
   }

   // Calculate imbalance
   double imbalance = (buyVolume - sellVolume) / (buyVolume + sellVolume);

   Print("Buy Volume: ", buyVolume);
   Print("Sell Volume: ", sellVolume);
   Print("Imbalance: ", imbalance);

   // Trading decisions based on imbalance
   if(imbalance > 0.3) // Strong buy side
   {
      Print("Strong buying pressure - consider long entries");
   }
   else if(imbalance < -0.3) // Strong sell side
   {
      Print("Strong selling pressure - consider short entries");
   }
   else
   {
      Print("Balanced order book - wait for breakout");
   }
}
```

### Example 4: Multi-Symbol Trading

```mql5
// Trade multiple symbols based on correlation
void TradeCorrelatedSymbols()
{
   string symbols[] = {"EURUSD", "GBPUSD", "USDCHF"};
   double prices[3];

   // Get current prices
   for(int i = 0; i < ArraySize(symbols); i++)
   {
      prices[i] = SymbolInfoDouble(symbols[i], SYMBOL_ASK);
   }

   // Simple correlation analysis (EURUSD and GBPUSD should move together)
   double priceDiff = prices[0] - prices[1]; // EURUSD - GBPUSD
   double avgDiff = 0.0010; // Historical average difference
   double threshold = 0.0020; // Trading threshold

   if(MathAbs(priceDiff - avgDiff) > threshold)
   {
      // Trade the divergence
      if(priceDiff > avgDiff + threshold)
      {
         // EURUSD stronger than GBPUSD - buy EURUSD, sell GBPUSD
         PlaceMarketOrder(POSITION_TYPE_BUY, 0.1, "EURUSD");
         PlaceMarketOrder(POSITION_TYPE_SELL, 0.1, "GBPUSD");
      }
      else
      {
         // GBPUSD stronger than EURUSD - sell EURUSD, buy GBPUSD
         PlaceMarketOrder(POSITION_TYPE_SELL, 0.1, "EURUSD");
         PlaceMarketOrder(POSITION_TYPE_BUY, 0.1, "GBPUSD");
      }
   }
}
```

### Example 5: Historical Trade Analysis

```mql5
// Analyze trading history
void AnalyzeTradingHistory(int days = 30)
{
   datetime from = TimeCurrent() - (days * 86400);
   double totalVolume = 0.0;
   double totalProfit = 0.0;
   int winningTrades = 0;
   int losingTrades = 0;

   // Get deal history
   for(int i = 0; i < HistoryDealTotal(); i++)
   {
      MqlTradeHistory deal;
      if(HistoryDealGet(i, deal))
      {
         if(deal.time >= from && deal.entry == DEAL_ENTRY_OUT)
         {
            totalVolume += deal.volume;
            totalProfit += deal.profit + deal.commission + deal.swap;

            if(deal.profit + deal.commission + deal.swap > 0)
            {
               winningTrades++;
            }
            else
            {
               losingTrades++;
            }
         }
      }
   }

   // Calculate statistics
   double winRate = (winningTrades + losingTrades > 0) ?
                    (double)winningTrades / (winningTrades + losingTrades) * 100 : 0;
   double avgProfit = (winningTrades + losingTrades > 0) ?
                      totalProfit / (winningTrades + losingTrades) : 0;

   Print("=== Trading Analysis (", days, " days) ===");
   Print("Total Volume: ", totalVolume);
   Print("Total Profit: ", totalProfit);
   Print("Winning Trades: ", winningTrades);
   Print("Losing Trades: ", losingTrades);
   Print("Win Rate: ", DoubleToString(winRate, 1), "%");
   Print("Average Profit: ", DoubleToString(avgProfit, 2));

   // Update visual indicators
   UpdateAnalysisDisplay(totalProfit, winRate);
}
```

---

## See Also

- [Account Information](account_info.md) - Account properties and information
- [Market Information](market_info.md) - Symbol properties and trading conditions
- [Common Functions](common_functions.md) - Trading functions
- [Error Codes](error_codes.md) - Trading error handling

---

## External Resources

### Official Documentation

- [Trade Constants - Overview](https://www.mql5.com/en/docs/constants/tradingconstants) - Main trading constants page
- [History Database Properties](https://www.mql5.com/en/docs/constants/tradingconstants/enum_series_info_integer) - Series information constants
- [Order Properties](https://www.mql5.com/en/docs/constants/tradingconstants/orderproperties) - Order property enumerations
- [Position Properties](https://www.mql5.com/en/docs/constants/tradingconstants/positionproperties) - Position property enumerations
- [Deal Properties](https://www.mql5.com/en/docs/constants/tradingconstants/dealproperties) - Deal property enumerations

### Related Documentation

- [Trade Operations](trading_operations.md) - Complete trading functions reference
- [Market Depth](market_depth.md) - Order book and DOM functions
- [Trading Signals](trading_signals.md) - Signal trading functions

---

**Last Updated:** 2025-02-01
**Total Constants:** 100+
**Total Sections:** 10

---

## Notes

- Use `OrderGet()` to retrieve order information
- Use `PositionGet()` to retrieve position information
- Use `DealGet()` to retrieve deal information
- Market depth data available via `MarketBookGet()`
- Trading operations use `OrderSend()` with trade request structures
- Always check return codes and handle errors appropriately
- Use `OnTradeTransaction()` for real-time trade event handling