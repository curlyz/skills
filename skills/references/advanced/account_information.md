# Account Information - MQL5 Reference

Complete reference for account information functions in MQL5, including AccountInfoDouble, AccountInfoInteger, and AccountInfoString.

## Overview

To obtain information about the current account, MQL5 provides three main functions:
- `AccountInfoDouble()` - Returns account properties of double type
- `AccountInfoInteger()` - Returns account properties of long/integer type
- `AccountInfoString()` - Returns account properties of string type

## Table of Contents

- [AccountInfoDouble](#accountinfodouble)
- [AccountInfoInteger](#accountinfointeger)
- [AccountInfoString](#accountinfostring)
- [Enumerations](#enumerations)
- [Usage Examples](#usage-examples)
- [Best Practices](#best-practices)

---

## AccountInfoDouble

Returns the value of an account property of double type.

### Syntax

```mql5
double AccountInfoDouble(
    ENUM_ACCOUNT_INFO_DOUBLE property_id  // Property identifier
);
```

### Parameters

| Parameter | Description |
|-----------|-------------|
| `property_id` | Property identifier from `ENUM_ACCOUNT_INFO_DOUBLE` enumeration |

### Return Value

Value of double type containing the requested account property.

### ENUM_ACCOUNT_INFO_DOUBLE

| Identifier | Description | Type |
|------------|-------------|------|
| `ACCOUNT_BALANCE` | Account balance in the deposit currency | double |
| `ACCOUNT_CREDIT` | Account credit in the deposit currency | double |
| `ACCOUNT_PROFIT` | Current profit of an account in the deposit currency | double |
| `ACCOUNT_EQUITY` | Account equity in the deposit currency | double |
| `ACCOUNT_MARGIN` | Account margin used in the deposit currency | double |
| `ACCOUNT_MARGIN_FREE` | Free margin of an account in the deposit currency | double |
| `ACCOUNT_MARGIN_LEVEL` | Account margin level in percents | double |
| `ACCOUNT_MARGIN_SO_CALL` | Margin call level (expressed in percents or currency depending on ACCOUNT_MARGIN_SO_MODE) | double |
| `ACCOUNT_MARGIN_SO_SO` | Margin stop out level (expressed in percents or currency depending on ACCOUNT_MARGIN_SO_MODE) | double |
| `ACCOUNT_MARGIN_INITIAL` | Initial margin - amount reserved on an account to cover margin of all pending orders | double |
| `ACCOUNT_MARGIN_MAINTENANCE` | Maintenance margin - minimum equity reserved on an account to cover minimum amount of all open positions | double |
| `ACCOUNT_ASSETS` | The current assets of an account | double |
| `ACCOUNT_LIABILITIES` | The current liabilities on an account | double |
| `ACCOUNT_COMMISSION_BLOCKED` | The current blocked commission amount on an account | double |

### Example

```mql5
void OnStart()
{
    // Show all the information available from AccountInfoDouble()
    printf("ACCOUNT_BALANCE =   %G", AccountInfoDouble(ACCOUNT_BALANCE));
    printf("ACCOUNT_CREDIT =   %G", AccountInfoDouble(ACCOUNT_CREDIT));
    printf("ACCOUNT_PROFIT =   %G", AccountInfoDouble(ACCOUNT_PROFIT));
    printf("ACCOUNT_EQUITY =   %G", AccountInfoDouble(ACCOUNT_EQUITY));
    printf("ACCOUNT_MARGIN =   %G", AccountInfoDouble(ACCOUNT_MARGIN));
    printf("ACCOUNT_MARGIN_FREE =   %G", AccountInfoDouble(ACCOUNT_MARGIN_FREE));
    printf("ACCOUNT_MARGIN_LEVEL =   %G", AccountInfoDouble(ACCOUNT_MARGIN_LEVEL));
    printf("ACCOUNT_MARGIN_SO_CALL = %G", AccountInfoDouble(ACCOUNT_MARGIN_SO_CALL));
    printf("ACCOUNT_MARGIN_SO_SO = %G", AccountInfoDouble(ACCOUNT_MARGIN_SO_SO));
}
```

---

## AccountInfoInteger

Returns the value of an account property of long/integer type.

### Syntax

```mql5
long AccountInfoInteger(
    ENUM_ACCOUNT_INFO_INTEGER property_id  // Property identifier
);
```

### Parameters

| Parameter | Description |
|-----------|-------------|
| `property_id` | Property identifier from `ENUM_ACCOUNT_INFO_INTEGER` enumeration |

### Return Value

Value of long type containing the requested account property.

### ENUM_ACCOUNT_INFO_INTEGER

| Identifier | Description | Type |
|------------|-------------|------|
| `ACCOUNT_LOGIN` | Account number | long |
| `ACCOUNT_TRADE_MODE` | Account trade mode | ENUM_ACCOUNT_TRADE_MODE |
| `ACCOUNT_LEVERAGE` | Account leverage | long |
| `ACCOUNT_LIMIT_ORDERS` | Maximum allowed number of active pending orders | int |
| `ACCOUNT_MARGIN_SO_MODE` | Mode for setting the minimal allowed margin | ENUM_ACCOUNT_STOPOUT_MODE |
| `ACCOUNT_TRADE_ALLOWED` | Allowed trade for the current account | bool |
| `ACCOUNT_TRADE_EXPERT` | Allowed trade for an Expert Advisor | bool |
| `ACCOUNT_MARGIN_MODE` | Margin calculation mode | ENUM_ACCOUNT_MARGIN_MODE |
| `ACCOUNT_CURRENCY_DIGITS` | Number of decimal places in account currency for accurate display of trading results | int |
| `ACCOUNT_FIFO_CLOSE` | Indication that positions can only be closed by FIFO rule (true) | bool |
| `ACCOUNT_HEDGE_ALLOWED` | Allowed opposite positions on a single symbol | bool |

### Example

```mql5
void OnStart()
{
    // Show all the information available from AccountInfoInteger()
    printf("ACCOUNT_LOGIN =   %d", AccountInfoInteger(ACCOUNT_LOGIN));
    printf("ACCOUNT_LEVERAGE =   %d", AccountInfoInteger(ACCOUNT_LEVERAGE));

    bool thisAccountTradeAllowed = AccountInfoInteger(ACCOUNT_TRADE_ALLOWED);
    bool EATradeAllowed = AccountInfoInteger(ACCOUNT_TRADE_EXPERT);

    ENUM_ACCOUNT_TRADE_MODE tradeMode = (ENUM_ACCOUNT_TRADE_MODE)AccountInfoInteger(ACCOUNT_TRADE_MODE);
    ENUM_ACCOUNT_STOPOUT_MODE stopOutMode = (ENUM_ACCOUNT_STOPOUT_MODE)AccountInfoInteger(ACCOUNT_MARGIN_SO_MODE);

    // Inform about the possibility to perform a trade operation
    if(thisAccountTradeAllowed)
        Print("Trade for this account is permitted");
    else
        Print("Trade for this account is prohibited!");

    // Find out if it is possible to trade by Expert Advisors
    if(EATradeAllowed)
        Print("Trade by Expert Advisors is permitted for this account");
    else
        Print("Trade by Expert Advisors is prohibited for this account!");

    // Find out the account type
    switch(tradeMode)
    {
        case(ACCOUNT_TRADE_MODE_DEMO):
            Print("This is a demo account");
            break;
        case(ACCOUNT_TRADE_MODE_CONTEST):
            Print("This is a competition account");
            break;
        default:
            Print("This is a real account!");
    }

    // Find out the StopOut level setting mode
    switch(stopOutMode)
    {
        case(ACCOUNT_STOPOUT_MODE_PERCENT):
            Print("The StopOut level is specified percentage");
            break;
        default:
            Print("The StopOut level is specified in monetary terms");
    }
}
```

---

## AccountInfoString

Returns the value of an account property of string type.

### Syntax

```mql5
string AccountInfoString(
    ENUM_ACCOUNT_INFO_STRING property_id  // Property identifier
);
```

### Parameters

| Parameter | Description |
|-----------|-------------|
| `property_id` | Property identifier from `ENUM_ACCOUNT_INFO_STRING` enumeration |

### Return Value

Value of string type containing the requested account property.

### ENUM_ACCOUNT_INFO_STRING

| Identifier | Description | Type |
|------------|-------------|------|
| `ACCOUNT_NAME` | Client name | string |
| `ACCOUNT_SERVER` | Trade server name | string |
| `ACCOUNT_CURRENCY` | Account currency | string |
| `ACCOUNT_COMPANY` | Name of a company that serves the account | string |

### Example

```mql5
void OnStart()
{
    // Show all the information available from AccountInfoString()
    Print("The name of the broker = ", AccountInfoString(ACCOUNT_COMPANY));
    Print("Deposit currency = ", AccountInfoString(ACCOUNT_CURRENCY));
    Print("Client name = ", AccountInfoString(ACCOUNT_NAME));
    Print("The name of the trade server = ", AccountInfoString(ACCOUNT_SERVER));
}
```

---

## Enumerations

### ENUM_ACCOUNT_TRADE_MODE

Account types available on a trade server.

| Identifier | Description |
|------------|-------------|
| `ACCOUNT_TRADE_MODE_DEMO` | Demo account |
| `ACCOUNT_TRADE_MODE_CONTEST` | Contest account |
| `ACCOUNT_TRADE_MODE_REAL` | Real account |

### ENUM_ACCOUNT_STOPOUT_MODE

Modes for setting the minimum allowed margin.

| Identifier | Description |
|------------|-------------|
| `ACCOUNT_STOPOUT_MODE_PERCENT` | Account stop out mode in percents |
| `ACCOUNT_STOPOUT_MODE_MONEY` | Account stop out mode in money |

When equity is not enough for maintaining open positions, Stop Out (forced closing) occurs. The minimum margin level can be set in percentage or in monetary terms.

### ENUM_ACCOUNT_MARGIN_MODE

Margin calculation modes.

| Identifier | Description |
|------------|-------------|
| `ACCOUNT_MARGIN_MODE_RETAIL_NETTING` | Used for OTC markets in "netting" mode (only one position per symbol). Margin calculated based on SYMBOL_TRADE_CALC_MODE |
| `ACCOUNT_MARGIN_MODE_EXCHANGE` | Used for exchange markets. Margin calculated based on discounts specified in symbol settings |
| `ACCOUNT_MARGIN_MODE_RETAIL_HEDGING` | Used for exchange markets with individual positions (hedging, multiple positions per symbol). Margin calculated based on SYMBOL_TRADE_CALC_MODE taking into account SYMBOL_MARGIN_HEDGED |

---

## Usage Examples

### Complete Account Information Script

```mql5
//+------------------------------------------------------------------+
//| Script program start function                                    |
//+------------------------------------------------------------------+
void OnStart()
{
    // Name of the company
    string company = AccountInfoString(ACCOUNT_COMPANY);

    // Name of the client
    string name = AccountInfoString(ACCOUNT_NAME);

    // Account number
    long login = AccountInfoInteger(ACCOUNT_LOGIN);

    // Name of the server
    string server = AccountInfoString(ACCOUNT_SERVER);

    // Account currency
    string currency = AccountInfoString(ACCOUNT_CURRENCY);

    // Demo, contest or real account
    ENUM_ACCOUNT_TRADE_MODE account_type = (ENUM_ACCOUNT_TRADE_MODE)AccountInfoInteger(ACCOUNT_TRADE_MODE);

    // Transform the enumeration value into an understandable form
    string trade_mode;
    switch(account_type)
    {
        case ACCOUNT_TRADE_MODE_DEMO:
            trade_mode = "demo";
            break;
        case ACCOUNT_TRADE_MODE_CONTEST:
            trade_mode = "contest";
            break;
        default:
            trade_mode = "real";
            break;
    }

    // Stop Out is set in percentage or money
    ENUM_ACCOUNT_STOPOUT_MODE stop_out_mode = (ENUM_ACCOUNT_STOPOUT_MODE)AccountInfoInteger(ACCOUNT_MARGIN_SO_MODE);

    // Get the value of the levels when Margin Call and Stop Out occur
    double margin_call = AccountInfoDouble(ACCOUNT_MARGIN_SO_CALL);
    double stop_out = AccountInfoDouble(ACCOUNT_MARGIN_SO_SO);

    // Show brief account information
    PrintFormat("The account of the client '%s' #%d %s opened in '%s' on the server '%s'",
                name, login, trade_mode, company, server);
    PrintFormat("Account currency - %s, MarginCall and StopOut levels are set in %s",
                currency, (stop_out_mode == ACCOUNT_STOPOUT_MODE_PERCENT) ? "percentage" : " money");
    PrintFormat("MarginCall=%G, StopOut=%G", margin_call, stop_out);
}
```

### Check Trading Permissions

```mql5
bool CanTrade()
{
    // Check if trading is allowed for this account
    bool accountAllowed = (bool)AccountInfoInteger(ACCOUNT_TRADE_ALLOWED);
    if(!accountAllowed)
    {
        Print("Trading is not allowed for this account");
        return false;
    }

    // Check if Expert Advisors are allowed to trade
    bool eaAllowed = (bool)AccountInfoInteger(ACCOUNT_TRADE_EXPERT);
    if(!eaAllowed)
    {
        Print("Expert Advisors are not allowed to trade on this account");
        return false;
    }

    return true;
}
```

### Calculate Margin Level

```mql5
double GetMarginLevel()
{
    double equity = AccountInfoDouble(ACCOUNT_EQUITY);
    double margin = AccountInfoDouble(ACCOUNT_MARGIN);

    if(margin > 0)
        return (equity / margin) * 100.0;
    else
        return 0;
}
```

### Check Margin Call and Stop Out

```mql5
void CheckMarginLevels()
{
    double marginLevel = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);
    double marginCall = AccountInfoDouble(ACCOUNT_MARGIN_SO_CALL);
    double stopOut = AccountInfoDouble(ACCOUNT_MARGIN_SO_SO);

    Print("Current Margin Level: ", marginLevel, "%");

    if(marginLevel <= stopOut)
    {
        Print("WARNING: STOP OUT LEVEL REACHED!");
    }
    else if(marginLevel <= marginCall)
    {
        Print("WARNING: MARGIN CALL LEVEL REACHED!");
    }
}
```

---

## Best Practices

### 1. Always Check Trading Permissions

Before performing any trading operations, verify that trading is allowed:

```mql5
if(!(bool)AccountInfoInteger(ACCOUNT_TRADE_ALLOWED))
{
    Print("Trading not allowed for this account");
    return;
}

if(!(bool)AccountInfoInteger(ACCOUNT_TRADE_EXPERT))
{
    Print("Expert Advisor trading disabled");
    return;
}
```

### 2. Monitor Free Margin

Always check free margin before opening new positions:

```mql5
double freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
double requiredMargin = 1000; // Calculate based on your position

if(freeMargin < requiredMargin)
{
    Print("Insufficient free margin");
    return;
}
```

### 3. Handle Different Account Types

Different account types may have different rules:

```mql5
ENUM_ACCOUNT_TRADE_MODE accountType = (ENUM_ACCOUNT_TRADE_MODE)AccountInfoInteger(ACCOUNT_TRADE_MODE);

switch(accountType)
{
    case ACCOUNT_TRADE_MODE_DEMO:
        // Safe to test new strategies
        break;
    case ACCOUNT_TRADE_MODE_REAL:
        // Apply extra risk management
        break;
    case ACCOUNT_TRADE_MODE_CONTEST:
        // Special contest rules may apply
        break;
}
```

### 4. Display Monetary Values Properly

Use the account currency digits for proper formatting:

```mql5
int digits = (int)AccountInfoInteger(ACCOUNT_CURRENCY_DIGITS);
string currency = AccountInfoString(ACCOUNT_CURRENCY);

double balance = AccountInfoDouble(ACCOUNT_BALANCE);
PrintFormat("Balance: %.*f %s", digits, balance, currency);
```

### 5. Monitor Margin Level

Set up continuous monitoring of margin level:

```mql5
void OnTick()
{
    static double lastMarginLevel = 0;
    double marginLevel = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);

    if(marginLevel != lastMarginLevel)
    {
        Print("Margin Level: ", marginLevel, "%");
        lastMarginLevel = marginLevel;

        if(marginLevel < 150) // Warning level
        {
            Print("Low margin level warning!");
        }
    }
}
```

### 6. Check FIFO Compliance

Some accounts require FIFO (First In First Out) closing:

```mql5
bool fifoRequired = (bool)AccountInfoInteger(ACCOUNT_FIFO_CLOSE);

if(fifoRequired)
{
    Print("This account requires FIFO closing of positions");
    // Implement FIFO position closing logic
}
```

### 7. Consider Hedging Permissions

Check if opposite positions are allowed:

```mql5
bool hedgeAllowed = (bool)AccountInfoInteger(ACCOUNT_HEDGE_ALLOWED);

if(!hedgeAllowed)
{
    Print("Hedging is not allowed on this account");
    // Adjust strategy accordingly
}
```

---

## Error Handling

Always check for errors when accessing account information:

```mql5
void SafeAccountInfo()
{
    ResetLastError();

    string company = AccountInfoString(ACCOUNT_COMPANY);

    if(GetLastError() != 0)
    {
        Print("Error getting account information: ", GetLastError());
        return;
    }

    Print("Company: ", company);
}
```

---

## Related Functions

- `SymbolInfoDouble()` - Get symbol properties of double type
- `SymbolInfoInteger()` - Get symbol properties of integer type
- `SymbolInfoString()` - Get symbol properties of string type
- `TerminalInfoInteger()` - Get terminal properties

---

## See Also

- [Trade Functions](./trading_functions.md)
- [Trade Constants](./trading_constants.md)
- [Order Functions](./order_functions.md)
