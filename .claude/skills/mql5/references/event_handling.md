# Event Handling

MQL5 programs can handle various events that occur in the terminal. This section describes the event handling functions.

## Table of Contents

- [Event Functions](#event-functions)
  - [OnTick](#ontick)
  - [OnTimer](#ontimer)
  - [OnChartEvent](#onchartevent)
  - [OnBookEvent](#onbookevent)
  - [OnTrade](#ontrade)
  - [OnTradeTransaction](#ontradetransaction)
- [See Also](#see-also)

## Event Functions

MQL5 provides predefined event handlers that are called automatically when specific events occur:

### OnTick

Handles the New Tick event.

```mql5
void OnTick();
```

**Called when:**
- A new quote arrives for the symbol of the chart where the Expert Advisor is running

**Note:**
This function is only available for Expert Advisors.

### OnTimer

Handles the Timer event.

```mql5
void OnTimer();
```

**Called when:**
- A timer event occurs (must be created with EventSetTimer())

**Example:**
```mql5
int OnInit()
  {
   EventSetTimer(60); // Set timer to 60 seconds
   return(INIT_SUCCEEDED);
  }

void OnTimer()
  {
   Print("Timer event occurred");
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
  }
```

### OnChartEvent

Handles Chart events.

```mql5
void OnChartEvent(
   const int id,                  // Event ID
   const long& lparam,             // Parameter of type long event
   const double& dparam,           // Parameter of type double event
   const string& sparam            // Parameter of type string event
   );
```

**Event IDs:**
- `CHARTEVENT_KEYDOWN` - Key press
- `CHARTEVENT_MOUSE_MOVE` - Mouse movement
- `CHARTEVENT_OBJECT_CREATE` - Graphical object creation
- `CHARTEVENT_OBJECT_DELETE` - Graphical object deletion
- `CHARTEVENT_OBJECT_CLICK` - Mouse click on a graphical object
- `CHARTEVENT_OBJECT_DRAG` - Dragging a graphical object with the mouse
- `CHARTEVENT_OBJECT_ENDEDIT` - Finished editing text in a graphical object
- `CHARTEVENT_CHART_CHANGE` - Chart resized or chart properties modified
- `CHARTEVENT_CLICK` - Mouse click on the chart
- `CHARTEVENT_CUSTOM_LAST` - Custom event ID

### OnBookEvent

Handles the Book event (Depth of Market changes).

```mql5
void OnBookEvent(
   const string& symbol  // Symbol name
   );
```

**Called when:**
- The Depth of Market changes for the specified symbol

**Note:**
You must subscribe to the book events using MarketBookAdd() before this handler will be called.

### OnTrade

Handles the Trade event.

```mql5
void OnTrade();
```

**Called when:**
- A trade event occurs (order execution, modification, deletion, etc.)

### OnTradeTransaction

Handles TradeTransaction events.

```mql5
void OnTradeTransaction(
   const MqlTradeTransaction& trans,
   const MqlTradeRequest& request,
   const MqlTradeResult& result
   );
```

**Parameters:**
- `trans`: Trade transaction structure
- `request`: Trade request structure
- `result`: Trade result structure

### OnCalculate

Main calculation function for custom indicators.

```mql5
int OnCalculate(
   const int rates_total,      // Size of input time series
   const int prev_calculated,   // Bars processed at previous call
   const datetime& time[],      // Time
   const double& open[],        // Open
   const double& high[],        // High
   const double& low[],         // Low
   const double& close[],       // Close
   const long& tick_volume[],   // Tick volume
   const long& volume[],        // Real volume
   const int& spread[]          // Spread
   );
```

**Return Value:**
Number of bars to be redrawn (usually rates_total).

### OnStart

Main function for scripts.

```mql5
void OnStart();
```

**Note:**
This is the entry point for scripts. Scripts execute once and then terminate.

## Event Management Functions

### EventSetTimer

Sets a timer.

```mql5
bool EventSetTimer(
   int seconds  // Number of seconds
   );
```

**Return Value:**
Returns true if successful, otherwise false.

### EventKillTimer

Deletes the timer.

```mql5
void EventKillTimer();
```

### EventSetMillisecondTimer

Sets a millisecond timer.

```mql5
bool EventSetMillisecondTimer(
   int milliseconds  // Number of milliseconds
   );
```

### ChartEvent

Custom event function that can be used to generate custom chart events.

```mql5
void EventChartCustom(
   long chart_id,          // Chart ID
   ushort custom_event_id, // Custom event ID
   long lparam,            // Parameter of type long
   double dparam,          // Parameter of type double
   string sparam           // Parameter of type string
   );
```

## MqlTradeTransaction Structure

```mql5
struct MqlTradeTransaction
{
  ENUM_TRADE_TRANSACTION_TYPE type;      // Transaction type
  ulong deal;                            // Deal ticket
  ulong order;                           // Order ticket
  string symbol;                         // Symbol name
  ENUM_TRADE_TRANSACTION_TYPE deal_type; // Deal type
  ENUM_ORDER_TYPE order_type;            // Order type
  double volume;                         // Volume
  double price;                          // Price
  double stoploss;                       // Stop Loss
  double takeprofit;                     // Take Profit
  datetime deal_time;                    // Deal time
};
```

## Transaction Types

- `TRADE_TRANSACTION_DEAL_ADD` - Adding a deal to history
- `TRADE_TRANSACTION_DEAL_UPDATE` - Modifying a deal in history
- `TRADE_TRANSACTION_DEAL_DELETE` - Deleting a deal from history
- `TRADE_TRANSACTION_ORDER_ADD` - Adding an order to the list
- `TRADE_TRANSACTION_ORDER_UPDATE` - Modifying an order
- `TRADE_TRANSACTION_ORDER_DELETE` - Removing an order
- `TRADE_TRANSACTION_HISTORY_ADD` - Adding an order to history
- `TRADE_TRANSACTION_HISTORY_UPDATE` - Modifying an order in history
- `TRADE_TRANSACTION_HISTORY_DELETE` - Removing an order from history
