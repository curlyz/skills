---
title: Account Information
source: https://www.mql5.com/en/docs/account
fetched: 2025-02-01
category: Market
---

# Account Information

**Source:** [https://www.mql5.com/en/docs/account](https://www.mql5.com/en/docs/account)

**Fetched:** 2025-02-01

---

## Table of Contents

- [Overview](#overview)
- [Functions Reference](#functions-reference)
- [Account Properties](#account-properties)
- [Practical Examples](#practical-examples)
- [Best Practices](#best-practices)
- [See Also](#see-also)

---

## Overview

Account information functions provide access to current trading account parameters and properties. These functions are essential for:

- Checking account balance and equity
- Monitoring margin levels and free margin
- Retrieving account currency and leverage
- Validating trading permissions
- Getting account identification information

**Available Functions:**

| Function | Return Type | Description |
|----------|-------------|-------------|
| `AccountInfoInteger()` | long | Returns integer account properties |
| `AccountInfoDouble()` | double | Returns double account properties |
| `AccountInfoString()` | string | Returns string account properties |

---

## Functions Reference

### AccountInfoInteger

Returns the value of an integer-type account property.

```mql5
long AccountInfoInteger(
   int property_id  // Property identifier
);
```

**Parameters:**
- `property_id`: [Property identifier](https://www.mql5.com/en/docs/constants/accountinformation/enum_account_info_integer) from `ENUM_ACCOUNT_INFO_INTEGER`

**Return Value:**
Value of `long` type.

**Common Properties:**
- `ACCOUNT_LOGIN` - Account number
- `ACCOUNT_TRADE_MODE` - Trade mode (demo, real, contest)
- `ACCOUNT_LEVERAGE` - Leverage
- `ACCOUNT_LIMIT_ORDERS` - Maximum allowed number of pending orders
- `ACCOUNT_MARGIN_SO_MODE` - Margin call mode
- `ACCOUNT_TRADE_ALLOWED` - Allowed trade for the current account
- `ACCOUNT_TRADE_EXPERT` - Allowed automated trading on the account

**Example:**
```mql5
long accountNumber = AccountInfoInteger(ACCOUNT_LOGIN);
long leverage = AccountInfoInteger(ACCOUNT_LEVERAGE);
bool canTrade = (bool)AccountInfoInteger(ACCOUNT_TRADE_ALLOWED);

Print("Account: ", accountNumber, " Leverage: 1:", leverage);
Print("Trading allowed: ", canTrade ? "Yes" : "No");
```

---

### AccountInfoDouble

Returns the value of a double-type account property.

```mql5
double AccountInfoDouble(
   int property_id  // Property identifier
);
```

**Parameters:**
- `property_id`: [Property identifier](https://www.mql5.com/en/docs/constants/accountinformation/enum_account_info_double) from `ENUM_ACCOUNT_INFO_DOUBLE`

**Return Value:**
Value of `double` type.

**Common Properties:**
- `ACCOUNT_BALANCE` - Account balance in the deposit currency
- `ACCOUNT_EQUITY` - Account equity in the deposit currency
- `ACCOUNT_MARGIN` - Margin requirements in the deposit currency
- `ACCOUNT_MARGIN_FREE` - Free margin to open new positions
- `ACCOUNT_MARGIN_LEVEL` - Margin level in percents
- `ACCOUNT_PROFIT` - Current profit of open positions
- `ACCOUNT_CURRENCY` - Account currency (deprecated, use AccountInfoString)

**Example:**
```mql5
double balance = AccountInfoDouble(ACCOUNT_BALANCE);
double equity = AccountInfoDouble(ACCOUNT_EQUITY);
double margin = AccountInfoDouble(ACCOUNT_MARGIN);
double freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
double profit = AccountInfoDouble(ACCOUNT_PROFIT);

Print("Balance: ", balance);
Print("Equity: ", equity);
Print("Margin: ", margin, " Free Margin: ", freeMargin);
Print("Floating P/L: ", profit);
```

---

### AccountInfoString

Returns the value of a string-type account property.

```mql5
string AccountInfoString(
   int property_id  // Property identifier
);
```

**Parameters:**
- `property_id`: [Property identifier](https://www.mql5.com/en/docs/constants/accountinformation/enum_account_info_string) from `ENUM_ACCOUNT_INFO_STRING`

**Return Value:**
Value of `string` type.

**Common Properties:**
- `ACCOUNT_NAME` - Client name
- `ACCOUNT_COMPANY` - Name of the company serving the account
- `ACCOUNT_CURRENCY` - Account currency
- `ACCOUNT_SERVER` - Trade server name

**Example:**
```mql5
string accountName = AccountInfoString(ACCOUNT_NAME);
string company = AccountInfoString(ACCOUNT_COMPANY);
string currency = AccountInfoString(ACCOUNT_CURRENCY);
string server = AccountInfoString(ACCOUNT_SERVER);

Print("Account: ", accountName);
Print("Broker: ", company);
Print("Currency: ", currency);
Print("Server: ", server);
```

---

## Account Properties

### Trade Modes (ACCOUNT_TRADE_MODE)

| Value | Description |
|-------|-------------|
| `ACCOUNT_TRADE_MODE_DEMO` | Demo account |
| `ACCOUNT_TRADE_MODE_CONTEST` | Contest account |
| `ACCOUNT_TRADE_MODE_REAL` | Real account |

### Margin Call Modes (ACCOUNT_MARGIN_SO_MODE)

| Value | Description |
|-------|-------------|
| `ACCOUNT_STOPOUT_MODE_PERCENT` | Margin call/stop out is in percents |
| `ACCOUNT_STOPOUT_MODE_MONEY` | Margin call/stop out is in money |

---

## Practical Examples

### Check Account Status

```mql5
void PrintAccountStatus() {
    // Get basic account info
    long accountNumber = AccountInfoInteger(ACCOUNT_LOGIN);
    string accountName = AccountInfoString(ACCOUNT_NAME);
    string currency = AccountInfoString(ACCOUNT_CURRENCY);
    long leverage = AccountInfoInteger(ACCOUNT_LEVERAGE);

    Print("=== Account Information ===");
    Print("Account Number: ", accountNumber);
    Print("Account Name: ", accountName);
    Print("Currency: ", currency);
    Print("Leverage: 1:", leverage);

    // Get financial status
    double balance = AccountInfoDouble(ACCOUNT_BALANCE);
    double equity = AccountInfoDouble(ACCOUNT_EQUITY);
    double margin = AccountInfoDouble(ACCOUNT_MARGIN);
    double freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
    double marginLevel = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);

    Print("Balance: ", balance, " ", currency);
    Print("Equity: ", equity, " ", currency);
    Print("Used Margin: ", margin, " ", currency);
    Print("Free Margin: ", freeMargin, " ", currency);

    if(marginLevel > 0)
        Print("Margin Level: ", marginLevel, "%");

    // Get trading permissions
    bool tradeAllowed = (bool)AccountInfoInteger(ACCOUNT_TRADE_ALLOWED);
    bool expertAllowed = (bool)AccountInfoInteger(ACCOUNT_TRADE_EXPERT);

    Print("Trading Allowed: ", tradeAllowed ? "Yes" : "No");
    Print("EA Trading Allowed: ", expertAllowed ? "Yes" : "No");
}
```

### Check Margin Level Safety

```mql5
bool IsMarginLevelSafe(double minMarginLevel = 100.0) {
    double marginLevel = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);

    // Margin level might be 0 if no open positions
    if(marginLevel == 0) {
        double margin = AccountInfoDouble(ACCOUNT_MARGIN);
        return (margin == 0);  // Safe if no margin used
    }

    return (marginLevel >= minMarginLevel);
}

void CheckMarginBeforeTrade(double lots) {
    double freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);

    // Calculate required margin (rough estimate)
    double requiredMargin = lots * 1000;  // Example calculation

    if(freeMargin < requiredMargin) {
        Print("Warning: Not enough free margin!");
        Print("Required: ", requiredMargin, " Available: ", freeMargin);
    } else {
        Print("Sufficient margin for trade");
    }
}
```

### Validate Trading Permissions

```mql5
bool CanTrade() {
    // Check if trading is allowed in terminal
    if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)) {
        Print("Trading is disabled in terminal settings");
        return false;
    }

    // Check if trading is allowed for account
    if(!AccountInfoInteger(ACCOUNT_TRADE_ALLOWED)) {
        Print("Trading is disabled for this account");
        return false;
    }

    // Check if EAs are allowed
    if(!AccountInfoInteger(ACCOUNT_TRADE_EXPERT)) {
        Print("Automated trading is disabled for this account");
        return false;
    }

    return true;
}
```

### Calculate Account Risk

```mql5
double CalculateAccountRiskPercent() {
    double balance = AccountInfoDouble(ACCOUNT_BALANCE);
    double equity = AccountInfoDouble(ACCOUNT_EQUITY);
    double profit = AccountInfoDouble(ACCOUNT_PROFIT);

    if(balance == 0) return 0;

    double drawdown = ((balance - equity) / balance) * 100.0;

    Print("Account Risk Analysis:");
    Print("Drawdown: ", drawdown, "%");
    Print("Floating P/L: ", profit);

    return drawdown;
}
```

### Monitor Account Growth

```mql5
void TrackAccountGrowth() {
    static double initialBalance = 0;

    if(initialBalance == 0) {
        initialBalance = AccountInfoDouble(ACCOUNT_BALANCE);
        Print("Initial balance set to: ", initialBalance);
        return;
    }

    double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    double growth = ((currentBalance - initialBalance) / initialBalance) * 100.0;

    Print("Account Growth: ", growth, "%");

    if(growth > 10) {
        Print("Milestone: Account grew more than 10%!");
    }
}
```

### Multi-Currency Account Analysis

```mql5
void AnalyzeAccountWithCurrencyConversion() {
    string accountCurrency = AccountInfoString(ACCOUNT_CURRENCY);
    double balance = AccountInfoDouble(ACCOUNT_BALANCE);
    double equity = AccountInfoDouble(ACCOUNT_EQUITY);

    Print("=== Account Summary ===");
    Print("Account Currency: ", accountCurrency);
    Print("Balance: ", balance, " ", accountCurrency);
    Print("Equity: ", equity, " ", accountCurrency);

    // Check profit/loss in different currencies
    double profit = AccountInfoDouble(ACCOUNT_PROFIT);
    Print("Floating P/L: ", profit, " ", accountCurrency);

    // Calculate profit percentage
    if(balance > 0) {
        double profitPercent = (profit / balance) * 100.0;
        Print("P/L Percentage: ", profitPercent, "%");
    }
}
```

### Performance Optimization Tips

**1. Cache Account Values**
```mql5
// Store account data to avoid repeated calls
struct AccountCache {
    double balance;
    double equity;
    double margin;
    double freeMargin;
    double profit;
    datetime lastUpdate;
};

AccountCache g_accountCache;

void UpdateAccountCache() {
    g_accountCache.balance = AccountInfoDouble(ACCOUNT_BALANCE);
    g_accountCache.equity = AccountInfoDouble(ACCOUNT_EQUITY);
    g_accountCache.margin = AccountInfoDouble(ACCOUNT_MARGIN);
    g_accountCache.freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
    g_accountCache.profit = AccountInfoDouble(ACCOUNT_PROFIT);
    g_accountCache.lastUpdate = TimeCurrent();
}

// Update cache periodically, not every tick
void OnTick() {
    static datetime lastCacheUpdate = 0;

    if(TimeCurrent() - lastCacheUpdate > 10) {  // Update every 10 seconds
        UpdateAccountCache();
        lastCacheUpdate = TimeCurrent();
    }

    // Use cached values for quick access
    if(g_accountCache.freeMargin < 100) {
        Print("Low margin warning!");
    }
}
```

**2. Efficient Margin Monitoring**
```mql5
// Track margin usage without excessive calls
void MonitorMarginEfficiently() {
    static double prevMarginLevel = 0;

    double marginLevel = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);

    // Only process on significant changes
    if(MathAbs(marginLevel - prevMarginLevel) > 5.0) {
        Print("Margin level changed: ", marginLevel, "%");
        prevMarginLevel = marginLevel;

        // Alert on critical levels
        if(marginLevel > 0 && marginLevel < 120) {
            Print("WARNING: Margin level critical!");
        }
    }
}
```

### Error Handling for Account Data

```mql5
bool GetSafeAccountDouble(int prop, double &value, string propName = "") {
    ResetLastError();
    value = AccountInfoDouble(prop);

    if(GetLastError() != 0) {
        Print("Error getting account property ", propName, ": ", GetLastError());
        return false;
    }

    return true;
}

bool ValidateAccountData() {
    double balance, equity, margin;

    if(!GetSafeAccountDouble(ACCOUNT_BALANCE, balance, "BALANCE")) return false;
    if(!GetSafeAccountDouble(ACCOUNT_EQUITY, equity, "EQUITY")) return false;
    if(!GetSafeAccountDouble(ACCOUNT_MARGIN, margin, "MARGIN")) return false;

    // Validate data consistency
    if(balance < 0) {
        Print("Invalid balance: ", balance);
        return false;
    }

    if(equity < 0) {
        Print("Invalid equity: ", equity);
        return false;
    }

    if(margin < 0) {
        Print("Invalid margin: ", margin);
        return false;
    }

    return true;
}
```

### Data Caching Considerations

Account information is cached by the terminal. Consider:

```mql5
// Account data refresh frequency
void OnTick() {
    // Account balance/equity update once per bar
    static datetime lastBarTime = 0;
    datetime currentBarTime = iTime(Symbol(), Period(), 0);

    if(currentBarTime != lastBarTime) {
        UpdateAccountSummary();
        lastBarTime = currentBarTime;
    }

    // Margin level needs more frequent updates
    static datetime lastMarginCheck = 0;
    if(TimeCurrent() - lastMarginCheck > 5) {  // Every 5 seconds
        CheckMarginLevel();
        lastMarginCheck = TimeCurrent();
    }
}
```

---

## Best Practices

### 1. Always Check Trading Permissions

Before attempting to trade, verify that trading is allowed:

```mql5
if(!AccountInfoInteger(ACCOUNT_TRADE_ALLOWED)) {
    Print("Trading not allowed on this account");
    return;
}
```

### 2. Monitor Margin Levels

Keep track of margin levels to avoid margin calls:

```mql5
double marginLevel = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);
if(marginLevel > 0 && marginLevel < 150) {
    Print("Warning: Margin level is low: ", marginLevel, "%");
}
```

### 3. Use Account Currency for Display

Always display monetary values with the account currency:

```mql5
string currency = AccountInfoString(ACCOUNT_CURRENCY);
double profit = AccountInfoDouble(ACCOUNT_PROFIT);
Print("Profit: ", profit, " ", currency);
```

### 4. Check Free Margin Before Opening Trades

```mql5
double freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
double requiredMargin = CalculateRequiredMargin(lots);

if(freeMargin < requiredMargin) {
    Print("Insufficient margin. Required: ", requiredMargin,
          " Available: ", freeMargin);
    return;
}
```

### 5. Use Account Info for Risk Management

```mql5
double CalculateLotSize(double riskPercent, double stopLossPips) {
    double balance = AccountInfoDouble(ACCOUNT_BALANCE);
    double riskAmount = balance * (riskPercent / 100.0);
    double pipValue = SymbolInfoDouble(_Symbol, SYMBOL_POINT);

    // Simplified calculation
    double lotSize = riskAmount / (stopLossPips * pipValue * 10);

    return NormalizeDouble(lotSize, 2);
}
```

### 6. Account Type Detection

```mql5
void DisplayAccountType() {
    ENUM_ACCOUNT_TRADE_MODE tradeMode = (ENUM_ACCOUNT_TRADE_MODE)AccountInfoInteger(ACCOUNT_TRADE_MODE);
    string accountType = "";

    switch(tradeMode) {
        case ACCOUNT_TRADE_MODE_DEMO:
            accountType = "DEMO";
            break;
        case ACCOUNT_TRADE_MODE_REAL:
            accountType = "REAL";
            break;
        case ACCOUNT_TRADE_MODE_CONTEST:
            accountType = "CONTEST";
            break;
    }

    Print("Account Type: ", accountType);
    Print("Account Number: ", AccountInfoInteger(ACCOUNT_LOGIN));
    Print("Company: ", AccountInfoString(ACCOUNT_COMPANY));
}
```

---

## Cross-References to Related Functions

### Market Information
Combine account data with symbol data:

```mql5
// Calculate position size based on account and symbol
double CalculatePositionSize(string symbol, double riskPercent, double slPips) {
    double balance = AccountInfoDouble(ACCOUNT_BALANCE);
    double riskAmount = balance * (riskPercent / 100.0);

    double tickValue = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_VALUE);
    double tickSize = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_SIZE);

    double pipValue = tickValue * (SymbolInfoDouble(symbol, SYMBOL_POINT) / tickSize);

    double lotSize = riskAmount / (slPips * pipValue);

    return NormalizeDouble(lotSize, 2);
}
```

See: [Market Information](market_info.md)

### Trading Functions
Account data influences trade execution:

```mql5
void OpenTradeWithRiskCheck() {
    // Check margin before trading
    double freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
    double requiredMargin = OrderCalcMargin(ORDER_TYPE_BUY, _Symbol, 0.1, ...);

    if(freeMargin < requiredMargin) {
        Print("Insufficient margin");
        return;
    }

    // Proceed with trade...
}
```

See: [Trading Functions](trading_functions.md)

## See Also

- [Market Information](market_info.md) - Symbol properties and market data
- [Account Information (Reference)](account_information.md) - Quick reference
- [Trading Functions](trading_functions.md) - Trading operations and order management
- [TerminalInfoInteger](checkup.md#terminalinfointeger) - Terminal properties
- [Trading Constants](trading_constants.md) - Account-related constants
- [Timeseries Functions](timeseries_functions.md) - Historical data access

**Official Documentation:** [MQL5 Account Information](https://www.mql5.com/en/docs/account)
