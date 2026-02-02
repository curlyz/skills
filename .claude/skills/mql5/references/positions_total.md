---
title: PositionsTotal
source: https://www.mql5.com/en/docs/trading/positionstotal
fetched: 2025-02-01
---

# PositionsTotal

* [OrderCalcMargin](/en/docs/trading/ordercalcmargin "OrderCalcMargin")
  * [OrderCalcProfit](/en/docs/trading/ordercalcprofit "OrderCalcProfit")
  * [OrderCheck](/en/docs/trading/ordercheck "OrderCheck")
  * [OrderSend](/en/docs/trading/ordersend "OrderSend")
  * [OrderSendAsync](/en/docs/trading/ordersendasync "OrderSendAsync")
  * PositionsTotal
  * [PositionGetSymbol](/en/docs/trading/positiongetsymbol "PositionGetSymbol")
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


# PositionsTotal

## Table of Contents
- [Description](#description)
- [Function Signature](#function-signature)
- [Parameters](#parameters)
- [Return Value](#return-value)
- [Account Margin Modes](#account-margin-modes)
- [Usage Examples](#usage-examples)
- [Error Handling](#error-handling)
- [Performance Considerations](#performance-considerations)
- [Common Use Cases](#common-use-cases)
- [Related Functions](#related-functions)

## Description

Returns the number of open positions on the account. This is the primary entry point for iterating through all open positions.

## Function Signature

```mql5
int PositionsTotal();
```

## Parameters

None.

## Return Value

Returns the number of open positions as an `int` value.

- Returns `0` if no positions are open
- Returns the total count of open positions across all symbols
- In netting mode, this represents unique symbols with positions
- In hedging mode, this represents the total number of individual positions

## Account Margin Modes

The behavior and interpretation of position counts varies by account margin mode:

### Netting Mode (ACCOUNT_MARGIN_MODE_RETAIL_NETTING, ACCOUNT_MARGIN_MODE_EXCHANGE)

- Only **one position per symbol** can exist
- Multiple trades on the same symbol merge into a single position
- Position count equals the number of symbols with open positions
- Example: 3 buy orders on EURUSD + 2 sell orders on EURUSD = 1 position

### Hedging Mode (ACCOUNT_MARGIN_MODE_RETAIL_HEDGING)

- **Multiple positions per symbol** are allowed
- Each trade can create a separate position
- Position count equals the total number of individual positions
- Example: 3 buy orders on EURUSD + 2 sell orders on EURUSD = 5 positions

### Detection Example

```mql5
void CheckAccountMode()
{
    long marginMode = AccountInfoInteger(ACCOUNT_MARGIN_MODE);

    switch(marginMode)
    {
        case ACCOUNT_MARGIN_MODE_RETAIL_NETTING:
            Print("Account mode: Retail Netting (one position per symbol)");
            break;

        case ACCOUNT_MARGIN_MODE_RETAIL_HEDGING:
            Print("Account mode: Retail Hedging (multiple positions per symbol)");
            break;

        case ACCOUNT_MARGIN_MODE_EXCHANGE:
            Print("Account mode: Exchange (one position per symbol)");
            break;
    }
}
```

## Usage Examples

### Basic Usage

```mql5
void OnStart()
{
    int total = PositionsTotal();
    Print("Number of open positions: ", total);
}
```

### Iterating Through All Positions

```mql5
void ListAllPositions()
{
    int total = PositionsTotal();

    if(total == 0)
    {
        Print("No open positions");
        return;
    }

    PrintFormat("Total open positions: %d", total);

    for(int i = 0; i < total; i++)
    {
        string symbol = PositionGetSymbol(i);
        if(symbol == "")
            continue;

        ulong ticket = PositionGetInteger(POSITION_TICKET);
        double volume = PositionGetDouble(POSITION_VOLUME);
        ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
        double profit = PositionGetDouble(POSITION_PROFIT);

        PrintFormat("[%d] %s #%I64u %s %.2f lots, Profit: %.2f",
                    i, symbol, ticket,
                    type == POSITION_TYPE_BUY ? "BUY" : "SELL",
                    volume, profit);
    }
}
```

### Calculate Total Exposure by Symbol

```mql5
void CalculateSymbolExposure()
{
    int total = PositionsTotal();

    if(total == 0)
        return;

    // Arrays to store exposure data
    string symbols[];
    double buyVolumes[];
    double sellVolumes[];

    ArrayResize(symbols, total);
    ArrayResize(buyVolumes, total);
    ArrayResize(sellVolumes, total);

    int symbolCount = 0;

    for(int i = 0; i < total; i++)
    {
        string symbol = PositionGetSymbol(i);
        if(symbol == "")
            continue;

        // Check if we already have this symbol
        bool found = false;
        for(int j = 0; j < symbolCount; j++)
        {
            if(symbols[j] == symbol)
            {
                found = true;
                break;
            }
        }

        if(!found)
        {
            symbols[symbolCount] = symbol;
            buyVolumes[symbolCount] = 0;
            sellVolumes[symbolCount] = 0;
            symbolCount++;
        }
    }

    // Calculate exposure for each symbol
    for(int i = 0; i < symbolCount; i++)
    {
        for(int j = 0; j < total; j++)
        {
            if(PositionGetSymbol(j) == symbols[i])
            {
                ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
                double volume = PositionGetDouble(POSITION_VOLUME);

                if(type == POSITION_TYPE_BUY)
                    buyVolumes[i] += volume;
                else
                    sellVolumes[i] += volume;
            }
        }

        PrintFormat("%s: BUY %.2f | SELL %.2f | NET %.2f",
                    symbols[i],
                    buyVolumes[i],
                    sellVolumes[i],
                    buyVolumes[i] - sellVolumes[i]);
    }
}
```

### Filter Positions by Magic Number

```mql5
void CountPositionsByMagic(long magicNumber)
{
    int total = PositionsTotal();
    int count = 0;
    double totalProfit = 0;

    for(int i = 0; i < total; i++)
    {
        ulong ticket = PositionGetTicket(i);
        if(ticket == 0)
            continue;

        long posMagic = PositionGetInteger(POSITION_MAGIC);

        if(posMagic == magicNumber)
        {
            count++;
            totalProfit += PositionGetDouble(POSITION_PROFIT);
        }
    }

    PrintFormat("Magic %I64d: %d positions, Total Profit: %.2f",
                magicNumber, count, totalProfit);
}
```

### Monitor Position Count Changes

```mql5
int g_lastPositionCount = 0;

void OnTick()
{
    int currentCount = PositionsTotal();

    if(currentCount != g_lastPositionCount)
    {
        if(currentCount > g_lastPositionCount)
            PrintFormat("Position opened. Total: %d", currentCount);
        else
            PrintFormat("Position closed. Total: %d", currentCount);

        g_lastPositionCount = currentCount;
    }
}
```

## Error Handling

### Checking for Positions

```mql5
bool HasOpenPositions()
{
    return PositionsTotal() > 0;
}
```

### Safe Iteration with Error Handling

```mql5
void SafeIterationExample()
{
    int total = PositionsTotal();

    for(int i = 0; i < total; i++)
    {
        ResetLastError();

        string symbol = PositionGetSymbol(i);

        if(symbol == "")
        {
            PrintFormat("Failed to get symbol at index %d. Error: %d",
                        i, GetLastError());
            continue;
        }

        // Continue processing position...
    }
}
```

### Validating Index Range

```mql5
void ProcessPositionByIndex(int index)
{
    int total = PositionsTotal();

    if(index < 0 || index >= total)
    {
        PrintFormat("Invalid index %d. Valid range: 0-%d", index, total - 1);
        return;
    }

    string symbol = PositionGetSymbol(index);
    // Process position...
}
```

## Performance Considerations

### Optimization Tips

1. **Cache the Count**
   ```mql5
   // Inefficient - calls function every iteration
   for(int i = 0; i < PositionsTotal(); i++) { }

   // Efficient - cache once
   int total = PositionsTotal();
   for(int i = 0; i < total; i++) { }
   ```

2. **Check for Empty Lists**
   ```mql5
   int total = PositionsTotal();
   if(total == 0)
       return; // Skip unnecessary processing
   ```

3. **Minimize Function Calls in Loops**
   ```mql5
   int total = PositionsTotal();
   for(int i = 0; i < total; i++)
   {
       // Get ticket once and reuse
       ulong ticket = PositionGetTicket(i);
       if(ticket == 0) continue;

       // Use ticket for subsequent operations
   }
   ```

4. **Consider Performance in OnTick**
   ```mql5
   // For high-frequency operations, consider caching
   static datetime lastCheck = 0;
   static int cachedCount = 0;

   if(TimeCurrent() - lastCheck > 1) // Check once per second
   {
       cachedCount = PositionsTotal();
       lastCheck = TimeCurrent();
   }
   ```

### Thread Safety

Position data can change between iterations. Always validate:

```mql5
void SafeIterationWithValidation()
{
    int total = PositionsTotal();

    for(int i = 0; i < total; i++)
    {
        string symbol = PositionGetSymbol(i);

        if(symbol == "")
            continue; // Position may have closed

        // Verify position still exists
        ulong ticket = PositionGetInteger(POSITION_TICKET);
        if(ticket == 0)
            continue;

        // Process position...
    }
}
```

## Common Use Cases

### Risk Management

```mql5
bool CheckMaxPositionsLimit(int maxPositions)
{
    return PositionsTotal() < maxPositions;
}

void OnTick()
{
    const int MAX_POSITIONS = 5;

    if(!CheckMaxPositionsLimit(MAX_POSITIONS))
    {
        Print("Maximum position limit reached");
        return;
    }

    // Proceed with trade logic...
}
```

### Position Summaries

```mql5
void PrintPositionSummary()
{
    int total = PositionsTotal();
    double totalProfit = 0;
    double totalVolume = 0;
    int buyCount = 0;
    int sellCount = 0;

    for(int i = 0; i < total; i++)
    {
        if(PositionGetTicket(i) == 0)
            continue;

        totalProfit += PositionGetDouble(POSITION_PROFIT);
        totalVolume += PositionGetDouble(POSITION_VOLUME);

        ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
        if(type == POSITION_TYPE_BUY)
            buyCount++;
        else
            sellCount++;
    }

    PrintFormat("=== Position Summary ===");
    PrintFormat("Total Positions: %d (%d BUY, %d SELL)", total, buyCount, sellCount);
    PrintFormat("Total Volume: %.2f lots", totalVolume);
    PrintFormat("Total Profit: %.2f", totalProfit);
}
```

### Multi-Symbol Monitoring

```mql5
void MonitorSymbolsOfInterest(string& watchSymbols[], int symbolCount)
{
    int total = PositionsTotal();

    for(int s = 0; s < symbolCount; s++)
    {
        bool hasPosition = false;

        for(int i = 0; i < total; i++)
        {
            string symbol = PositionGetSymbol(i);
            if(symbol == watchSymbols[s])
            {
                hasPosition = true;
                break;
            }
        }

        if(hasPosition)
            PrintFormat("Active position found on %s", watchSymbols[s]);
    }
}
```

### Grid/Pyramid Strategy Position Count

```mql5
int CountPyramidLevels(string symbol, long magicNumber)
{
    int total = PositionsTotal();
    int levels = 0;

    for(int i = 0; i < total; i++)
    {
        if(PositionGetSymbol(i) != symbol)
            continue;

        long magic = PositionGetInteger(POSITION_MAGIC);
        if(magic == magicNumber)
            levels++;
    }

    return levels;
}
```

## Related Functions

- [PositionGetSymbol()](/en/docs/trading/positiongetsymbol) - Get symbol by index
- [PositionGetTicket()](/en/docs/trading/positiongetticket) - Get ticket by index
- [PositionSelect()](/en/docs/trading/positionselect) - Select position by symbol
- [PositionSelectByTicket()](/en/docs/trading/positionselectbyticket) - Select position by ticket
- [PositionGetDouble()](/en/docs/trading/positiongetdouble) - Get double properties
- [PositionGetInteger()](/en/docs/trading/positiongetinteger) - Get integer properties
- [PositionGetString()](/en/docs/trading/positiongetstring) - Get string properties
- [OrdersTotal()](/en/docs/trading/orderstotal) - Count pending orders
- [HistoryDealsTotal()](/en/docs/trading/historydealstotal) - Count historical deals

## See Also

- [Position Properties](/en/docs/constants/tradingconstants/positionproperties)
- [Account Information](/en/docs/constants/environment_state/accountinformation)
- [Trade Functions](/en/docs/trading)
