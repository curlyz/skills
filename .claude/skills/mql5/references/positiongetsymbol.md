---
title: PositionGetSymbol
source: https://www.mql5.com/en/docs/trading/positiongetsymbol
fetched: 2025-02-01
---

# PositionGetSymbol

* [OrderCalcMargin](/en/docs/trading/ordercalcmargin "OrderCalcMargin")
  * [OrderCalcProfit](/en/docs/trading/ordercalcprofit "OrderCalcProfit")
  * [OrderCheck](/en/docs/trading/ordercheck "OrderCheck")
  * [OrderSend](/en/docs/trading/ordersend "OrderSend")
  * [OrderSendAsync](/en/docs/trading/ordersendasync "OrderSendAsync")
  * [PositionsTotal](/en/docs/trading/positionstotal "PositionsTotal")
  * PositionGetSymbol
  * [PositionSelect](/en/docs/trading/positionselect "PositionSelect")
  * [PositionSelectByTicket](/en/docs/trading/positionselectbyticket "PositionSelectByTicket")
  * [PositionGetDouble](/en/docs/trading/positiongetdouble "PositionGetDouble")
  * [PositionGetInteger](/en/docs/trading/positiongetinteger "PositionGetInteger")
  * [PositionGetString](/en/docs/trading/positiongetstring "PositionGetString")
  * [PositionGetTicket](/en/docs/trading/positiongetticket "PositionGetTicket")
  * [OrdersTotal](/en/docs/trading/orderstotal "OrdersTotal")
  * [OrderGetTicket](/en/docs/trading/ordergetticket "OrderGetTicket")
  * [OrderSelect](/en/docs/trading/orderselect "OrderSelect")
  * [OrderGetDouble](/en/docs/trading/ordergetdouble "OrderGetDouble")
  * [OrderGetInteger](/en/docs/trading/ordergetinteger "OrderGetInteger")
  * [OrderGetString](/en/docs/trading/ordergetstring "OrderGetString")
  * [HistorySelect](/en/docs/trading/historyselect "HistorySelect")
  * [HistorySelectByPosition](/en/docs/trading/historyselectbyposition "HistorySelectByPosition")
  * [HistoryOrderSelect](/en/docs/trading/historyorderselect "HistoryOrderSelect")
  * [HistoryOrdersTotal](/en/docs/trading/historyorderstotal "HistoryOrdersTotal")
  * [HistoryOrderGetTicket](/en/docs/trading/historyordergetticket "HistoryOrderGetTicket")
  * [HistoryOrderGetDouble](/en/docs/trading/historyordergetdouble "HistoryOrderGetDouble")
  * [HistoryOrderGetInteger](/en/docs/trading/historyordergetinteger "HistoryOrderGetInteger")
  * [HistoryOrderGetString](/en/docs/trading/historyordergetstring "HistoryOrderGetString")
  * [HistoryDealSelect](/en/docs/trading/historydealselect "HistoryDealSelect")
  * [HistoryDealsTotal](/en/docs/trading/historydealstotal "HistoryDealsTotal")
  * [HistoryDealGetTicket](/en/docs/trading/historydealgetticket "HistoryDealGetTicket")
  * [HistoryDealGetDouble](/en/docs/trading/historydealgetdouble "HistoryDealGetDouble")
  * [HistoryDealGetInteger](/en/docs/trading/historydealgetinteger "HistoryDealGetInteger")
  * [HistoryDealGetString](/en/docs/trading/historydealgetstring "HistoryDealGetString")


# PositionGetSymbol

## Table of Contents
- [Description](#description)
- [Function Signature](#function-signature)
- [Parameters](#parameters)
- [Return Value](#return-value)
- [Key Features](#key-features)
- [Usage Examples](#usage-examples)
- [Error Handling](#error-handling)
- [Performance Considerations](#performance-considerations)
- [Common Use Cases](#common-use-cases)
- [Related Functions](#related-functions)

## Description

Returns the symbol name of an open position by its index in the position list and **automatically selects the position** for further operations. This dual-purpose function is essential for iterating through positions and accessing their properties.

## Function Signature

```mql5
string PositionGetSymbol(
    int index  // Number in the list of positions
);
```

## Parameters

**index** `[in]`
- The index of the position in the list of open positions
- Valid range: `0` to `PositionsTotal() - 1`
- Indexing starts at 0
- Index order is not guaranteed to be consistent between calls

## Return Value

Returns the symbol name as a `string` value.

- **Success**: Returns the symbol name (e.g., "EURUSD", "GBPUSD")
- **Failure**: Returns an empty string ("")
- **On failure**: Call `GetLastError()` to get the error code

**Note**: When successful, the position is automatically selected, enabling subsequent calls to `PositionGetDouble()`, `PositionGetInteger()`, and `PositionGetString()`.

## Key Features

### Automatic Position Selection

The most important feature of `PositionGetSymbol()` is that it automatically selects the position:

```mql5
string symbol = PositionGetSymbol(0);
if(symbol != "")
{
    // Position is now selected - can use Get functions
    ulong ticket = PositionGetInteger(POSITION_TICKET);
    double volume = PositionGetDouble(POSITION_VOLUME);
}
```

### Account Margin Mode Behavior

The function behaves differently based on account margin mode:

**Netting Mode** (ACCOUNT_MARGIN_MODE_RETAIL_NETTING, ACCOUNT_MARGIN_MODE_EXCHANGE):
- One position per symbol maximum
- Symbol uniquely identifies the position

**Hedging Mode** (ACCOUNT_MARGIN_MODE_RETAIL_HEDGING):
- Multiple positions per symbol possible
- Returns symbol of position at specified index
- Same symbol may appear at multiple indices

## Usage Examples

### Basic Iteration Through All Positions

```mql5
void OnStart()
{
    int total = PositionsTotal();
    PrintFormat("Scanning %d open positions...", total);

    for(int i = 0; i < total; i++)
    {
        ResetLastError();
        string symbol = PositionGetSymbol(i);

        if(symbol != "")
        {
            ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
            ulong ticket = PositionGetInteger(POSITION_TICKET);
            double volume = PositionGetDouble(POSITION_VOLUME);

            PrintFormat("[%d] %s #%I64u %s %.2f lots",
                        i, symbol, ticket,
                        type == POSITION_TYPE_BUY ? "BUY" : "SELL",
                        volume);
        }
        else
        {
            PrintFormat("Failed to get position at index %d. Error: %d",
                        i, GetLastError());
        }
    }
}
```

### Filter Positions by Symbol

```mql5
bool HasPositionOnSymbol(string targetSymbol)
{
    int total = PositionsTotal();

    for(int i = 0; i < total; i++)
    {
        string symbol = PositionGetSymbol(i);
        if(symbol == targetSymbol)
            return true;
    }

    return false;
}

void CheckSymbolPositions()
{
    string symbols[] = {"EURUSD", "GBPUSD", "USDJPY"};

    for(int i = 0; i < ArraySize(symbols); i++)
    {
        if(HasPositionOnSymbol(symbols[i]))
            PrintFormat("Active position on %s", symbols[i]);
        else
            PrintFormat("No position on %s", symbols[i]);
    }
}
```

### Get Total Exposure by Symbol

```mql5
void CalculateSymbolExposure()
{
    int total = PositionsTotal();

    if(total == 0)
    {
        Print("No open positions");
        return;
    }

    // Collect unique symbols
    string uniqueSymbols[];
    int symbolCount = 0;

    for(int i = 0; i < total; i++)
    {
        string symbol = PositionGetSymbol(i);
        if(symbol == "")
            continue;

        // Check if symbol already in array
        bool found = false;
        for(int j = 0; j < symbolCount; j++)
        {
            if(uniqueSymbols[j] == symbol)
            {
                found = true;
                break;
            }
        }

        if(!found)
        {
            ArrayResize(uniqueSymbols, symbolCount + 1);
            uniqueSymbols[symbolCount] = symbol;
            symbolCount++;
        }
    }

    // Calculate exposure for each symbol
    PrintFormat("=== Symbol Exposure Summary ===");
    for(int i = 0; i < symbolCount; i++)
    {
        double buyVolume = 0;
        double sellVolume = 0;
        double totalProfit = 0;
        int positionCount = 0;

        for(int j = 0; j < total; j++)
        {
            if(PositionGetSymbol(j) == uniqueSymbols[i])
            {
                ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
                double volume = PositionGetDouble(POSITION_VOLUME);
                double profit = PositionGetDouble(POSITION_PROFIT);

                if(type == POSITION_TYPE_BUY)
                    buyVolume += volume;
                else
                    sellVolume += volume;

                totalProfit += profit;
                positionCount++;
            }
        }

        PrintFormat("%s: %d positions | BUY %.2f | SELL %.2f | NET %.2f | Profit %.2f",
                    uniqueSymbols[i],
                    positionCount,
                    buyVolume,
                    sellVolume,
                    buyVolume - sellVolume,
                    totalProfit);
    }
}
```

### Group Positions by Symbol

```mql5
struct SymbolPositionData
{
    string symbol;
    int buyCount;
    int sellCount;
    double buyVolume;
    double sellVolume;
    double totalProfit;
};

void GroupPositionsBySymbol()
{
    int total = PositionsTotal();

    if(total == 0)
        return;

    SymbolPositionData data[];
    int uniqueCount = 0;

    for(int i = 0; i < total; i++)
    {
        string symbol = PositionGetSymbol(i);
        if(symbol == "")
            continue;

        // Find or create entry for this symbol
        int index = -1;
        for(int j = 0; j < uniqueCount; j++)
        {
            if(data[j].symbol == symbol)
            {
                index = j;
                break;
            }
        }

        if(index == -1)
        {
            ArrayResize(data, uniqueCount + 1);
            index = uniqueCount;
            data[index].symbol = symbol;
            data[index].buyCount = 0;
            data[index].sellCount = 0;
            data[index].buyVolume = 0;
            data[index].sellVolume = 0;
            data[index].totalProfit = 0;
            uniqueCount++;
        }

        // Update position data
        ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
        double volume = PositionGetDouble(POSITION_VOLUME);
        double profit = PositionGetDouble(POSITION_PROFIT);

        if(type == POSITION_TYPE_BUY)
        {
            data[index].buyCount++;
            data[index].buyVolume += volume;
        }
        else
        {
            data[index].sellCount++;
            data[index].sellVolume += volume;
        }

        data[index].totalProfit += profit;
    }

    // Display results
    PrintFormat("=== Positions Grouped by Symbol ===");
    for(int i = 0; i < uniqueCount; i++)
    {
        PrintFormat("%s: %d BUY (%.2f) | %d SELL (%.2f) | Profit: %.2f",
                    data[i].symbol,
                    data[i].buyCount, data[i].buyVolume,
                    data[i].sellCount, data[i].sellVolume,
                    data[i].totalProfit);
    }
}
```

### Find Position with Highest/Lowest Profit by Symbol

```mql5
void FindBestAndWorstPosition(string symbol)
{
    int total = PositionsTotal();
    double maxProfit = -DBL_MAX;
    double minProfit = DBL_MAX;
    ulong bestTicket = 0;
    ulong worstTicket = 0;

    for(int i = 0; i < total; i++)
    {
        if(PositionGetSymbol(i) != symbol)
            continue;

        double profit = PositionGetDouble(POSITION_PROFIT);
        ulong ticket = PositionGetInteger(POSITION_TICKET);

        if(profit > maxProfit)
        {
            maxProfit = profit;
            bestTicket = ticket;
        }

        if(profit < minProfit)
        {
            minProfit = profit;
            worstTicket = ticket;
        }
    }

    if(bestTicket > 0)
        PrintFormat("Best %s position: #%I64u (Profit: %.2f)", symbol, bestTicket, maxProfit);

    if(worstTicket > 0)
        PrintFormat("Worst %s position: #%I64u (Profit: %.2f)", symbol, worstTicket, minProfit);
}
```

## Error Handling

### Robust Iteration Pattern

```mql5
void SafePositionIteration()
{
    int total = PositionsTotal();

    for(int i = 0; i < total; i++)
    {
        ResetLastError();
        string symbol = PositionGetSymbol(i);

        // Check for empty string
        if(symbol == "")
        {
            uint error = GetLastError();
            if(error != 0)
                PrintFormat("Error getting position %d: %d", i, error);
            continue;
        }

        // Verify position is still selected
        ulong ticket = PositionGetInteger(POSITION_TICKET);
        if(ticket == 0)
        {
            PrintFormat("Position %d closed during iteration", i);
            continue;
        }

        // Safe to process position
        ProcessSelectedPosition();
    }
}
```

### Index Validation

```mql5
bool IsValidIndex(int index)
{
    int total = PositionsTotal();
    return (index >= 0 && index < total);
}

string GetPositionSymbolSafe(int index)
{
    if(!IsValidIndex(index))
    {
        PrintFormat("Invalid position index: %d", index);
        return "";
    }

    ResetLastError();
    string symbol = PositionGetSymbol(index);

    if(symbol == "" && GetLastError() != 0)
    {
        PrintFormat("PositionGetSymbol(%d) failed with error: %d",
                    index, GetLastError());
    }

    return symbol;
}
```

### Handling Symbol Changes

```mql5
void MonitorSymbolPositions(string watchSymbols[], int symbolCount)
{
    int total = PositionsTotal();

    for(int i = 0; i < total; i++)
    {
        string symbol = PositionGetSymbol(i);
        if(symbol == "")
            continue;

        // Check if symbol is in watch list
        for(int j = 0; j < symbolCount; j++)
        {
            if(symbol == watchSymbols[j])
            {
                ulong ticket = PositionGetInteger(POSITION_TICKET);
                double profit = PositionGetDouble(POSITION_PROFIT);

                PrintFormat("Watching %s #%I64u: Profit %.2f",
                            symbol, ticket, profit);
                break;
            }
        }
    }
}
```

## Performance Considerations

### Optimization Tips

1. **Cache Symbol Check**
   ```mql5
   // Less efficient - compares strings repeatedly
   if(PositionGetSymbol(i) == "EURUSD") { }

   // More efficient - compare once
   string symbol = PositionGetSymbol(i);
   if(symbol == "EURUSD") { }
   ```

2. **Minimize Calls in Loops**
   ```mql5
   string symbol = PositionGetSymbol(i);
   if(symbol != "")
   {
       // Reuse symbol variable
       ulong ticket = PositionGetInteger(POSITION_TICKET);
       double volume = PositionGetDouble(POSITION_VOLUME);
       // ... more operations
   }
   ```

3. **Early Exit Patterns**
   ```mql5
   bool FindSymbolPosition(string targetSymbol)
   {
       int total = PositionsTotal();
       for(int i = 0; i < total; i++)
       {
           string symbol = PositionGetSymbol(i);
           if(symbol == targetSymbol)
               return true; // Found - exit early
       }
       return false;
   }
   ```

4. **Batch Symbol Processing**
   ```mql5
   // Collect symbols first, process once
   string symbols[];
   int count = 0;
   int total = PositionsTotal();

   for(int i = 0; i < total; i++)
   {
       string symbol = PositionGetSymbol(i);
       if(symbol != "")
       {
           ArrayResize(symbols, count + 1);
           symbols[count] = symbol;
           count++;
       }
   }

   // Process collected symbols
   for(int i = 0; i < count; i++)
   {
       ProcessSymbol(symbols[i]);
   }
   ```

### Thread Safety

Positions can close between iterations. Always validate:

```mql5
void ThreadSafeIteration()
{
    int total = PositionsTotal();

    for(int i = 0; i < total; i++)
    {
        string symbol = PositionGetSymbol(i);
        if(symbol == "")
            continue;

        // Verify position still exists
        ulong ticket = PositionGetInteger(POSITION_TICKET);
        if(ticket == 0)
            continue; // Position closed

        // Verify symbol matches
        string checkSymbol = PositionGetString(POSITION_SYMBOL);
        if(checkSymbol != symbol)
            continue; // Position changed

        // Safe to process
        ProcessPosition(ticket);
    }
}
```

## Common Use Cases

### Multi-Currency Portfolio Analysis

```mql5
void AnalyzePortfolio()
{
    int total = PositionsTotal();
    double totalProfit = 0;
    double totalVolume = 0;
    int symbolCount = 0;

    PrintFormat("=== Portfolio Analysis ===");

    for(int i = 0; i < total; i++)
    {
        string symbol = PositionGetSymbol(i);
        if(symbol == "")
            continue;

        ulong ticket = PositionGetInteger(POSITION_TICKET);
        double volume = PositionGetDouble(POSITION_VOLUME);
        double profit = PositionGetDouble(POSITION_PROFIT);
        ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

        PrintFormat("%s #%I64u %s %.2f lots -> Profit: %.2f",
                    symbol, ticket,
                    type == POSITION_TYPE_BUY ? "BUY" : "SELL",
                    volume, profit);

        totalProfit += profit;
        totalVolume += volume;
        symbolCount++;
    }

    PrintFormat("Portfolio Summary:");
    PrintFormat("  Symbols: %d", symbolCount);
    PrintFormat("  Total Volume: %.2f lots", totalVolume);
    PrintFormat("  Total Profit: %.2f", totalProfit);
}
```

### Currency Exposure Dashboard

```mql5
void CreateCurrencyDashboard()
{
    int total = PositionsTotal();

    if(total == 0)
    {
        Print("No positions to analyze");
        return;
    }

    // Group by base currency
    string currencies[];
    double exposures[];
    int currencyCount = 0;

    for(int i = 0; i < total; i++)
    {
        string symbol = PositionGetSymbol(i);
        if(symbol == "")
            continue;

        // Extract base currency (first 3 chars)
        string baseCurrency = StringSubstr(symbol, 0, 3);

        // Find or create currency entry
        int index = -1;
        for(int j = 0; j < currencyCount; j++)
        {
            if(currencies[j] == baseCurrency)
            {
                index = j;
                break;
            }
        }

        if(index == -1)
        {
            ArrayResize(currencies, currencyCount + 1);
            ArrayResize(exposures, currencyCount + 1);
            currencies[currencyCount] = baseCurrency;
            exposures[currencyCount] = 0;
            index = currencyCount;
            currencyCount++;
        }

        // Calculate exposure
        ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
        double volume = PositionGetDouble(POSITION_VOLUME);

        if(type == POSITION_TYPE_BUY)
            exposures[index] += volume; // Long base currency
        else
            exposures[index] -= volume; // Short base currency
    }

    // Display dashboard
    PrintFormat("=== Currency Exposure Dashboard ===");
    for(int i = 0; i < currencyCount; i++)
    {
        string exposureType = exposures[i] > 0 ? "LONG" : "SHORT";
        PrintFormat("%s: %.2f lots %s",
                    currencies[i],
                    MathAbs(exposures[i]),
                    exposureType);
    }
}
```

### Symbol-Specific Risk Management

```mql5
bool CheckSymbolRiskLimit(string symbol, double maxVolume)
{
    int total = PositionsTotal();
    double totalVolume = 0;

    for(int i = 0; i < total; i++)
    {
        if(PositionGetSymbol(i) == symbol)
        {
            totalVolume += PositionGetDouble(POSITION_VOLUME);
        }
    }

    return totalVolume < maxVolume;
}

void ValidateTradeRisk(string symbol, double newVolume)
{
    const double MAX_SYMBOL_VOLUME = 10.0;

    if(!CheckSymbolRiskLimit(symbol, MAX_SYMBOL_VOLUME - newVolume))
    {
        PrintFormat("Risk limit exceeded for %s", symbol);
        return;
    }

    PrintFormat("Trade within risk limits for %s", symbol);
}
```

### Correlation Check

```mql5
bool CheckCorrelatedPositions(string symbol1, string symbol2)
{
    int total = PositionsTotal();
    bool hasSymbol1 = false;
    bool hasSymbol2 = false;

    for(int i = 0; i < total; i++)
    {
        string symbol = PositionGetSymbol(i);
        if(symbol == symbol1)
            hasSymbol1 = true;
        if(symbol == symbol2)
            hasSymbol2 = true;

        if(hasSymbol1 && hasSymbol2)
            return true;
    }

    return false;
}

void WarnAboutCorrelation()
{
    string correlatedPairs[][2] = {
        {"EURUSD", "GBPUSD"},
        {"AUDUSD", "NZDUSD"},
        {"EURJPY", "USDJPY"}
    };

    for(int i = 0; i < ArraySize(correlatedPairs); i++)
    {
        if(CheckCorrelatedPositions(correlatedPairs[i][0], correlatedPairs[i][1]))
        {
            PrintFormat("Warning: You have positions on correlated pairs %s and %s",
                        correlatedPairs[i][0], correlatedPairs[i][1]);
        }
    }
}
```

## Related Functions

- [PositionsTotal()](/en/docs/trading/positionstotal) - Get total position count
- [PositionGetTicket()](/en/docs/trading/positiongetticket) - Get ticket by index
- [PositionSelect()](/en/docs/trading/positionselect) - Select position by symbol
- [PositionSelectByTicket()](/en/docs/trading/positionselectbyticket) - Select position by ticket
- [PositionGetDouble()](/en/docs/trading/positiongetdouble) - Get double properties
- [PositionGetInteger()](/en/docs/trading/positiongetinteger) - Get integer properties
- [PositionGetString()](/en/docs/trading/positiongetstring) - Get string properties

## See Also

- [Position Properties](/en/docs/constants/tradingconstants/positionproperties)
- [Account Information](/en/docs/constants/environment_state/accountinformation)
- [Trade Functions](/en/docs/trading)
