# Custom Symbols

Custom symbols in MQL5 allow you to create and manage your own financial instruments for testing, analysis, or simulation purposes. This is particularly useful for:
- Backtesting strategies on historical data
- Creating synthetic instruments
- Testing with custom price data
- Simulating market conditions

## Overview

Custom symbols exist only in the client terminal and are not tied to any broker's trade server. You have full control over their properties, price history, and even tick data.

## Core Functions

### Symbol Management

#### CustomSymbolCreate
```mql5
bool CustomSymbolCreate(
   const string             symbol_name,      // Symbol name
   const string             symbol_path = "", // Path in Custom Symbols folder
   const string             symbol_origin = ""  // Base symbol name (optional)
);
```

Creates a new custom symbol.

**Parameters:**
- `symbol_name`: Name for the custom symbol (e.g., "MyCustomSymbol")
- `symbol_path`: Optional subfolder in "Custom Symbols" directory
- `symbol_origin`: Optional base symbol to copy properties from

**Return:** `true` if successful, `false` otherwise

**Example:**
```mql5
// Create a custom symbol based on EURUSD
if(!CustomSymbolCreate("MyForex", "Forex", "EURUSD")) {
    Print("Error creating custom symbol: ", GetLastError());
    return INIT_FAILED;
}

// Create a completely custom symbol
if(!CustomSymbolCreate("MyCrypto", "Crypto")) {
    Print("Error: ", GetLastError());
}
```

#### CustomSymbolDelete
```mql5
bool CustomSymbolDelete(const string symbol_name);
```

Deletes a custom symbol and all its data.

**Example:**
```mql5
// Cleanup on deinitialization
void OnDeinit(const int reason) {
    if(reason == REASON_REMOVE) {
        CustomSymbolDelete("MyCustomSymbol");
    }
}
```

#### CustomSymbolClone
```mql5
bool CustomSymbolClone(
   const string symbol_target,  // New symbol name
   const string symbol_source   // Source symbol name
);
```

Clones an existing symbol (custom or regular) to a new custom symbol.

**Example:**
```mql5
// Clone EURUSD to create a test symbol
if(CustomSymbolClone("EURUSD_Test", "EURUSD")) {
    Print("Cloned successfully");
}
```

### Setting Symbol Properties

#### CustomSymbolSetInteger
```mql5
bool CustomSymbolSetInteger(
   const string   symbol_name,
   const ENUM_SYMBOL_INFO_INTEGER property_id,
   long           value
);
```

Sets integer-type properties for a custom symbol.

**Common Properties:**
- `SYMBOL_DIGITS`: Number of decimal places
- `SYMBOL_SPREAD`: Spread in points
- `SYMBOL_TRADE_MODE`: Trade mode (disabled, full, close only, etc.)
- `SYMBOL_START_TIME`: First quote date
- `SYMBOL_EXPIRATION_TIME`: Expiration time (if applicable)
- `SYMBOL_TRADE_STOPS_LEVEL`: Minimal distance in points from current price
- `SYMBOL_TRADE_FREEZE_LEVEL`: Freeze level in points

**Example:**
```mql5
// Configure custom symbol properties
CustomSymbolSetInteger("MyForex", SYMBOL_DIGITS, 5);
CustomSymbolSetInteger("MyForex", SYMBOL_SPREAD, 10);
CustomSymbolSetInteger("MyForex", SYMBOL_TRADE_MODE, SYMBOL_TRADE_MODE_FULL);
CustomSymbolSetInteger("MyForex", SYMBOL_TRADE_STOPS_LEVEL, 50);
CustomSymbolSetInteger("MyForex", SYMBOL_TRADE_FREEZE_LEVEL, 30);
```

#### CustomSymbolSetDouble
```mql5
bool CustomSymbolSetDouble(
   const string   symbol_name,
   const ENUM_SYMBOL_INFO_DOUBLE property_id,
   double         value
);
```

Sets double-type properties for a custom symbol.

**Common Properties:**
- `SYMBOL_POINT`: Point value
- `SYMBOL_POINT*10`: Tick size
- `SYMBOL_VOLUME_MIN`: Minimum trade volume
- `SYMBOL_VOLUME_MAX`: Maximum trade volume
- `SYMBOL_VOLUME_STEP`: Volume step
- `SYMBOL_BID`: Current bid price
- `SYMBOL_ASK`: Current ask price
- `SYMBOL_SWAP_LONG`: Long swap value
- `SYMBOL_SWAP_SHORT`: Short swap value
- `SYMBOL_MARGIN_INITIAL`: Initial margin requirement
- `SYMBOL_MARGIN_MAINTENANCE`: Maintenance margin

**Example:**
```mql5
// Set trading parameters
CustomSymbolSetDouble("MyForex", SYMBOL_POINT, 0.00001);
CustomSymbolSetDouble("MyForex", SYMBOL_VOLUME_MIN, 0.01);
CustomSymbolSetDouble("MyForex", SYMBOL_VOLUME_MAX, 100.0);
CustomSymbolSetDouble("MyForex", SYMBOL_VOLUME_STEP, 0.01);
CustomSymbolSetDouble("MyForex", SYMBOL_SWAP_LONG, -0.5);
CustomSymbolSetDouble("MyForex", SYMBOL_SWAP_SHORT, 0.3);
```

#### CustomSymbolSetString
```mql5
bool CustomSymbolSetString(
   const string   symbol_name,
   const ENUM_SYMBOL_INFO_STRING property_id,
   string         value
);
```

Sets string-type properties for a custom symbol.

**Common Properties:**
- `SYMBOL_DESCRIPTION`: Symbol description
- `SYMBOL_BASIS`: Basis asset name
- `SYMBOL_FORMULA`: Pricing formula
- `SYMBOL_CURRENCY_BASE`: Base currency
- `SYMBOL_CURRENCY_PROFIT`: Profit currency
- `SYMBOL_CURRENCY_MARGIN`: Margin currency
- `SYMBOL_BANK`: Source bank

**Example:**
```mql5
// Set symbol metadata
CustomSymbolSetString("MyForex", SYMBOL_DESCRIPTION, "Custom Forex Symbol");
CustomSymbolSetString("MyForex", SYMBOL_CURRENCY_BASE, "USD");
CustomSymbolSetString("MyForex", SYMBOL_CURRENCY_PROFIT, "USD");
CustomSymbolSetString("MyForex", SYMBOL_CURRENCY_MARGIN, "USD");
```

#### CustomSymbolSetMarginRate
```mql5
bool CustomSymbolSetMarginRate(
   const string               symbol_name,
   const ENUM_ORDER_TYPE      order_type,     // Order type
   const ENUM_POSITION_TYPE   position_type,  // Position direction
   double                     rate            // Margin rate
);
```

Sets margin requirements for different order/position types.

**Example:**
```mql5
// Set different margin rates for buy/sell
CustomSymbolSetMarginRate("MyForex", ORDER_TYPE_BUY, POSITION_TYPE_BUY, 1.0);
CustomSymbolSetMarginRate("MyForex", ORDER_TYPE_SELL, POSITION_TYPE_SELL, 1.0);
CustomSymbolSetMarginRate("MyForex", ORDER_TYPE_BUY, POSITION_TYPE_SELL, 2.0); // Hedge margin
```

### Session Configuration

#### CustomSymbolSetSessionQuote
```mql5
bool CustomSymbolSetSessionQuote(
   const string      symbol_name,
   const ENUM_DAY_OF_WEEK day_of_week,
   datetime          session_from,
   datetime          session_to
);
```

Sets quotation session hours for a specific day.

**Days of Week:**
- `SUNDAY`, `MONDAY`, `TUESDAY`, `WEDNESDAY`, `THURSDAY`, `FRIDAY`, `SATURDAY`

**Example:**
```mql5
// Set Forex trading hours (Monday-Friday)
for(int day = MONDAY; day <= FRIDAY; day++) {
    CustomSymbolSetSessionQuote("MyForex", (ENUM_DAY_OF_WEEK)day,
                                StringToTime("00:00"),
                                StringToTime("23:59"));
}
```

#### CustomSymbolSetSessionTrade
```mql5
bool CustomSymbolSetSessionTrade(
   const string      symbol_name,
   const ENUM_DAY_OF_WEEK day_of_week,
   datetime          session_from,
   datetime          session_to
);
```

Sets trading session hours for a specific day.

**Example:**
```mql5
// Set market hours (9 AM to 5 PM)
CustomSymbolSetSessionTrade("MyStocks", MONDAY,
                           StringToTime("09:00"),
                           StringToTime("17:00"));
```

### Price History Management

#### CustomRatesUpdate
```mql5
int CustomRatesUpdate(
   const string   symbol_name,
   const MqlRates& rates[]
);
```

Adds missing bars and updates existing bars in the custom symbol's history.

**MqlRates Structure:**
```mql5
struct MqlRates {
    datetime time;      // Period start time
    double   open;      // Open price
    double   high;      // High price
    double   low;       // Low price
    double   close;     // Close price
    long     tick_volume; // Tick volume
    int      spread;    // Spread
    long     real_volume; // Trade volume
};
```

**Example:**
```mql5
// Update price history
MqlRates rates[];
CopyRates("EURUSD", PERIOD_H1, 0, 100, rates);
CustomRatesUpdate("MyForex", rates);
```

#### CustomRatesReplace
```mql5
int CustomRatesReplace(
   const string   symbol_name,
   datetime      start_time,
   datetime      stop_time,
   const MqlRates& rates[]
);
```

Completely replaces price history for the specified time range.

**Example:**
```mql5
// Replace specific period
MqlRates new_data[];
// ... populate new_data ...
CustomRatesReplace("MyForex",
                   StringToTime("2024.01.01"),
                   TimeCurrent(),
                   new_data);
```

#### CustomRatesDelete
```mql5
bool CustomRatesDelete(
   const string symbol_name,
   datetime    start_time,
   datetime    stop_time
);
```

Deletes all bars from the price history in the specified time interval.

**Example:**
```mql5
// Clear old data
CustomRatesDelete("MyForex",
                  StringToTime("2020.01.01"),
                  StringToTime("2023.12.31"));
```

### Tick Data Management

#### CustomTicksAdd
```mql5
int CustomTicksAdd(
   const string   symbol_name,
   const MqlTick& ticks[]
);
```

Adds ticks to the custom symbol's history. The symbol must be selected in Market Watch.

**MqlTick Structure:**
```mql5
struct MqlTick {
    datetime     time;           // Last price update time
    double       bid;            // Current bid price
    double       ask;            // Current ask price
    double       last;           // Current last price
    ulong        volume;         // Volume for current last price
    long         time_msc;       // Time in milliseconds
    uint         flags;          // Tick flags
};
```

**Example:**
```mql5
// Add synthetic ticks
MqlTick ticks[];
ArrayResize(ticks, 1000);

for(int i = 0; i < 1000; i++) {
    ticks[i].time = TimeCurrent() - (1000 - i) * PeriodSeconds();
    ticks[i].bid = 1.1000 + (double)i / 10000;
    ticks[i].ask = ticks[i].bid + 0.0001;
    ticks[i].volume = 100;
    ticks[i].flags = TICK_FLAG_BID | TICK_FLAG_ASK;
}

CustomTicksAdd("MyForex", ticks);
```

#### CustomTicksReplace
```mql5
int CustomTicksReplace(
   const string   symbol_name,
   datetime      start_time,
   datetime      stop_time,
   const MqlTick& ticks[]
);
```

Completely replaces tick history for the specified time range.

**Example:**
```mql5
// Replace tick data for specific period
MqlTick new_ticks[];
// ... populate new_ticks ...
CustomTicksReplace("MyForex",
                   StringToTime("2024.01.01 00:00"),
                   StringToTime("2024.01.01 23:59"),
                   new_ticks);
```

#### CustomTicksDelete
```mql5
bool CustomTicksDelete(
   const string symbol_name,
   datetime    start_time,
   datetime    stop_time
);
```

Deletes all ticks from the history in the specified time interval.

**Example:**
```mql5
// Remove ticks from specific period
CustomTicksDelete("MyForex",
                  StringToTime("2024.01.01 00:00"),
                  StringToTime("2024.01.01 01:00"));
```

### Market Depth (DOM)

#### CustomBookAdd
```mql5
bool CustomBookAdd(
   const string      symbol_name,
   const MqlBookInfo& books[]
);
```

Passes the Depth of Market (DOM) status for a custom symbol.

**MqlBookInfo Structure:**
```mql5
struct MqlBookInfo {
    long        volume;       // Volume
    double      price;        // Price
    int         type;         // Order type: 1=sell, 2=buy, >2=market orders
};
```

**Example:**
```mql5
// Simulate DOM
MqlBookInfo book_info[];
ArrayResize(book_info, 10);

// Add 5 buy orders
for(int i = 0; i < 5; i++) {
    book_info[i].price = 1.1000 - i * 0.0001;
    book_info[i].volume = 100 * (5 - i);
    book_info[i].type = BOOK_TYPE_BUY;
}

// Add 5 sell orders
for(int i = 5; i < 10; i++) {
    book_info[i].price = 1.1000 + (i - 5) * 0.0001;
    book_info[i].volume = 100 * (10 - i);
    book_info[i].type = BOOK_TYPE_SELL;
}

CustomBookAdd("MyForex", book_info);
```

## Complete Example: Creating a Custom Symbol

```mql5
//+------------------------------------------------------------------+
//| Script: Create Custom Symbol                                    |
//+------------------------------------------------------------------+
#property script_show_inputs

input string InputSymbolName = "MyCustomForex";
input string BaseSymbol = "EURUSD";

//+------------------------------------------------------------------+
//| Script program start function                                    |
//+------------------------------------------------------------------+
void OnStart() {
    // Step 1: Create custom symbol
    if(!CustomSymbolCreate(InputSymbolName, "Custom", BaseSymbol)) {
        Print("Error creating symbol: ", GetLastError());
        return;
    }
    Print("Custom symbol created: ", InputSymbolName);

    // Step 2: Configure properties
    CustomSymbolSetInteger(InputSymbolName, SYMBOL_DIGITS, 5);
    CustomSymbolSetInteger(InputSymbolName, SYMBOL_SPREAD, 10);
    CustomSymbolSetInteger(InputSymbolName, SYMBOL_TRADE_MODE,
                          SYMBOL_TRADE_MODE_FULL);
    CustomSymbolSetInteger(InputSymbolName, SYMBOL_TRADE_STOPS_LEVEL, 50);

    CustomSymbolSetDouble(InputSymbolName, SYMBOL_POINT, 0.00001);
    CustomSymbolSetDouble(InputSymbolName, SYMBOL_VOLUME_MIN, 0.01);
    CustomSymbolSetDouble(InputSymbolName, SYMBOL_VOLUME_MAX, 100.0);
    CustomSymbolSetDouble(InputSymbolName, SYMBOL_VOLUME_STEP, 0.01);

    CustomSymbolSetString(InputSymbolName, SYMBOL_DESCRIPTION,
                         "My Custom Forex Symbol");
    CustomSymbolSetString(InputSymbolName, SYMBOL_CURRENCY_BASE, "USD");
    CustomSymbolSetString(InputSymbolName, SYMBOL_CURRENCY_PROFIT, "USD");

    // Step 3: Set trading sessions
    for(int day = MONDAY; day <= FRIDAY; day++) {
        CustomSymbolSetSessionQuote(InputSymbolName, (ENUM_DAY_OF_WEEK)day,
                                   StringToTime("00:00"),
                                   StringToTime("23:59"));
        CustomSymbolSetSessionTrade(InputSymbolName, (ENUM_DAY_OF_WEEK)day,
                                   StringToTime("00:00"),
                                   StringToTime("23:59"));
    }

    // Step 4: Copy price history from base symbol
    MqlRates rates[];
    if(CopyRates(BaseSymbol, PERIOD_H1, 0, 1000, rates) > 0) {
        CustomRatesUpdate(InputSymbolName, rates);
        Print("Copied ", ArraySize(rates), " bars");
    }

    // Step 5: Add to Market Watch
    if(SymbolSelect(InputSymbolName, true)) {
        Print("Symbol added to Market Watch");
    }

    Print("Custom symbol setup complete!");
}
```

## Complete Example: Creating Synthetic Data

```mql5
//+------------------------------------------------------------------+
//| Create Synthetic Price Data                                      |
//+------------------------------------------------------------------+
void CreateSyntheticData(string symbol_name) {
    MqlRates rates[];
    datetime start_time = StringToTime("2020.01.01");
    int num_bars = 10000;

    ArrayResize(rates, num_bars);

    // Generate random walk data
    double price = 1.1000;
    for(int i = 0; i < num_bars; i++) {
        rates[i].time = start_time + i * PeriodSeconds(PERIOD_H1);
        rates[i].open = price;
        rates[i].close = price + (double)MathRand() / 32767.0 * 0.0020 - 0.0010;
        rates[i].high = MathMax(rates[i].open, rates[i].close) +
                       (double)MathRand() / 32767.0 * 0.0005;
        rates[i].low = MathMin(rates[i].open, rates[i].close) -
                      (double)MathRand() / 32767.0 * 0.0005;
        rates[i].tick_volume = (long)(MathRand() % 1000) + 100;
        rates[i].spread = 10;
        rates[i].real_volume = rates[i].tick_volume;

        price = rates[i].close;
    }

    // Add data to custom symbol
    int added = CustomRatesUpdate(symbol_name, rates);
    Print("Added ", added, " synthetic bars");
}
```

## Best Practices

### 1. Symbol Naming
- Use descriptive names: `MySymbol_Backtest`, `TestCrypto_BTCUSD`
- Avoid spaces and special characters
- Use underscore for separation: `My_Forex_Symbol`

### 2. Error Handling
Always check return values:
```mql5
if(!CustomSymbolCreate(name, path, origin)) {
    int error = GetLastError();
    Print("Failed to create symbol (error ", error, ")");
    return false;
}
```

### 3. Resource Cleanup
Clean up custom symbols when no longer needed:
```mql5
void OnDeinit(const int reason) {
    if(reason == REASON_REMOVE) {
        CustomSymbolDelete("MyCustomSymbol");
    }
}
```

### 4. Market Watch Management
Add symbols to Market Watch before use:
```mql5
if(!SymbolSelect(symbol_name, true)) {
    Print("Failed to add symbol to Market Watch");
}
```

### 5. Data Validation
Validate data before adding:
```mql5
for(int i = 0; i < ArraySize(rates); i++) {
    if(rates[i].high < rates[i].low) {
        Print("Invalid bar at index ", i);
        // Fix or skip
    }
}
```

## Performance Considerations

1. **Batch Operations**: Add data in batches rather than one by one
2. **Memory Management**: Release large arrays after use
3. **Update Frequency**: Avoid frequent updates during trading hours
4. **Data Size**: Consider file sizes when working with extensive histories

## Use Cases

### 1. Backtesting Strategy
```mql5
// Create symbol with historical data
CustomSymbolCreate("Backtest_EURUSD", "", "EURUSD");
// Copy 10 years of data
MqlRates rates[];
CopyRates("EURUSD", PERIOD_D1, 0, 3650, rates);
CustomRatesUpdate("Backtest_EURUSD", rates);
```

### 2. Synthetic Asset Creation
```mql5
// Create index from multiple assets
CustomSymbolCreate("MyIndex", "");
// Calculate and set index prices
```

### 3. Scenario Testing
```mql5
// Create stress test scenario
CustomSymbolCreate("StressTest", "");
// Add extreme price movements
```

### 4. Spread Analysis
```mql5
// Create symbol with custom spread
CustomSymbolCreate("WideSpread", "EURUSD");
CustomSymbolSetInteger("WideSpread", SYMBOL_SPREAD, 100);
```

## Related Functions

- `SymbolSelect()`: Add/remove symbol from Market Watch
- `CopyRates()`: Copy price data from custom symbol
- `SymbolInfoInteger()`, `SymbolInfoDouble()`, `SymbolInfoString()`: Read symbol properties

## See Also

- [Price Data](trading_functions.md) - Working with price data
- [Indicator Functions](indicators.md) - Using indicators with custom symbols
- [Strategy Testing](https://www.mql5.com/en/articles/27) - Testing strategies
