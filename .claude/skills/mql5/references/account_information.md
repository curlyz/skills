# Account Information (Quick Reference)

**Source:** https://www.mql5.com/en/docs/account

## Description

Functions that return parameters of the current account.

## Functions

| Function | Action |
| --- | --- |
| AccountInfoDouble | Returns a value of double type of the corresponding account property |
| AccountInfoInteger | Returns a value of integer type (bool, int or long) of the corresponding account property |
| AccountInfoString | Returns a value string type corresponding account property |

## Quick Examples

### Basic Account Info
```mql5
// Get account number
long login = AccountInfoInteger(ACCOUNT_LOGIN);

// Get balance
double balance = AccountInfoDouble(ACCOUNT_BALANCE);

// Get account currency
string currency = AccountInfoString(ACCOUNT_CURRENCY);

// Check if trading allowed
bool canTrade = (bool)AccountInfoInteger(ACCOUNT_TRADE_ALLOWED);
```

### Margin Information
```mql5
double equity = AccountInfoDouble(ACCOUNT_EQUITY);
double margin = AccountInfoDouble(ACCOUNT_MARGIN);
double freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
double marginLevel = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);
```

## Properties Reference

### Integer Properties
- `ACCOUNT_LOGIN` - Account number
- `ACCOUNT_TRADE_MODE` - Trade mode (demo/real/contest)
- `ACCOUNT_LEVERAGE` - Leverage (e.g., 100, 200, 500)
- `ACCOUNT_LIMIT_ORDERS` - Maximum pending orders allowed
- `ACCOUNT_MARGIN_SO_MODE` - Margin calculation mode
- `ACCOUNT_TRADE_ALLOWED` - Trading allowed for this account
- `ACCOUNT_TRADE_EXPERT` - Automated trading allowed

### Double Properties
- `ACCOUNT_BALANCE` - Account balance
- `ACCOUNT_EQUITY` - Account equity (balance + floating P/L)
- `ACCOUNT_MARGIN` - Used margin
- `ACCOUNT_MARGIN_FREE` - Free margin available
- `ACCOUNT_MARGIN_LEVEL` - Margin level in percentage
- `ACCOUNT_PROFIT` - Current profit/loss of open positions

### String Properties
- `ACCOUNT_NAME` - Client name
- `ACCOUNT_COMPANY` - Broker company name
- `ACCOUNT_CURRENCY` - Account deposit currency
- `ACCOUNT_SERVER` - Trade server name

## See Also

- [Account Information (Detailed)](account_info.md) - Comprehensive guide with examples
- [Market Information](market_info.md) - Symbol properties and market data
- [Trading Functions](trading_functions.md) - Trading operations
