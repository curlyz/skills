# UI Controls in MQL5

MQL5 provides a comprehensive set of UI controls for creating interactive panels, dialogs, and interfaces on MetaTrader 5 charts.

## Overview

The Controls library includes:
- **Dialog panels** (CDialog, CAppDialog)
- **Buttons** (CButton)
- **Input fields** (CEdit, CSpinBox)
- **Labels** (CLabel)
- **Lists and combos** (CListBox, CComboBox)
- **Checkboxes and radio buttons** (CCheckBox, CRadioGroup)
- **Charts and progress bars** (CChart, CProgressBar)

## Basic Dialog Panel

### Creating a Simple Dialog

```mql5
#include <Controls/Dialog.mqh>
#include <Controls/Button.mqh>

CAppDialog dialog;

int OnInit() {
    // Create dialog
    if(!dialog.Create(0, "My Dialog", 0, 50, 50, 350, 250)) {
        return INIT_FAILED;
    }

    // Set dialog properties
    dialog.Caption("My Trading Panel");
    dialog.BackColor(clrWhite);

    // Run dialog
    dialog.Run();

    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) {
    dialog.Destroy();
}
```

## Common Controls

### Button

```mql5
#include <Controls/Button.mqh>

CButton *buyButton, *sellButton;

int OnInit() {
    dialog.Create(0, "Trading Panel", 0, 50, 50, 300, 200);

    // Create buy button
    buyButton = new CButton();
    buyButton.Create(0, "BuyButton", 20, 20, 100, 30);
    buyButton.Text("BUY");
    buyButton.Color(clrWhite);
    buyButton.ColorBackground(clrGreen);
    dialog.Add(buyButton);

    // Create sell button
    sellButton = new CButton();
    sellButton.Create(0, "SellButton", 140, 20, 100, 30);
    sellButton.Text("SELL");
    sellButton.Color(clrWhite);
    sellButton.ColorBackground(clrRed);
    dialog.Add(sellButton);

    dialog.Run();
    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) {
    delete buyButton;
    delete sellButton;
    dialog.Destroy();
}

void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam) {
    if(id == CHARTEVENT_CUSTOM + 1) {
        if(lparam == buyButton.Id()) {
            Print("Buy button clicked");
            ExecuteBuy();
        }
        else if(lparam == sellButton.Id()) {
            Print("Sell button clicked");
            ExecuteSell();
        }
    }
}
```

### Label

```mql5
#include <Controls/Label.mqh>

CLabel *priceLabel;

void CreatePriceLabel() {
    priceLabel = new CLabel();
    priceLabel.Create(0, "PriceLabel", 20, 70, 200, 20);
    priceLabel.Text("Price: 0.00000");
    priceLabel.FontSize(12);
    priceLabel.Color(clrBlack);
    dialog.Add(priceLabel);
}

void UpdatePriceLabel() {
    double bid = SymbolInfoDouble(Symbol(), SYMBOL_BID);
    priceLabel.Text("Price: " + DoubleToString(bid, 5));
}
```

### Edit Box

```mql5
#include <Controls/Edit.mqh>

CEdit *lotSizeEdit;

void CreateLotSizeInput() {
    lotSizeEdit = new CEdit();
    lotSizeEdit.Create(0, "LotSizeEdit", 20, 100, 100, 20);
    lotSizeEdit.Text("0.1");
    lotSizeEdit.MaxValue(100.0);
    lotSizeEdit.MinValue(0.01);
    lotSizeEdit.StepValue(0.01);
    dialog.Add(lotSizeEdit);
}

double GetLotSize() {
    return StringToDouble(lotSizeEdit.Text());
}
```

### Check Box

```mql5
#include <Controls/CheckBox.mqh>

CCheckBox *trailingCheck;

void CreateCheckBox() {
    trailingCheck = new CCheckBox();
    trailingCheck.Create(0, "TrailingCheck", 20, 130, 150, 20);
    trailingCheck.Text("Use Trailing Stop");
    trailingCheck.Check(false);
    dialog.Add(trailingCheck);
}

bool UseTrailingStop() {
    return trailingCheck.Checked();
}
```

### Combo Box

```mql5
#include <Controls/ComboBox.mqh>

CComboBox *timeframeCombo;

void CreateComboBox() {
    timeframeCombo = new CComboBox();
    timeframeCombo.Create(0, "TimeframeCombo", 20, 160, 150, 200);
    timeframeCombo.AddItem("M1", PERIOD_M1);
    timeframeCombo.AddItem("M5", PERIOD_M5);
    timeframeCombo.AddItem("M15", PERIOD_M15);
    timeframeCombo.AddItem("H1", PERIOD_H1);
    timeframeCombo.AddItem("H4", PERIOD_H4);
    timeframeCombo.AddItem("D1", PERIOD_D1);
    timeframeCombo.Select(0);
    dialog.Add(timeframeCombo);
}

int GetSelectedTimeframe() {
    return (int)timeframeCombo.ItemData(timeframeCombo.Select());
}
```

### List Box

```mql5
#include <Controls/ListBox.mqh>

CListBox *symbolsList;

void CreateListBox() {
    symbolsList = new CListBox();
    symbolsList.Create(0, "SymbolsList", 20, 190, 150, 100);

    // Add items
    string symbols[] = {"EURUSD", "GBPUSD", "USDJPY", "AUDUSD"};
    for(int i = 0; i < ArraySize(symbols); i++) {
        symbolsList.AddItem(symbols[i]);
    }

    symbolsList.Select(0);
    symbolsList.MultiSelect(false);
    dialog.Add(symbolsList);
}

string GetSelectedSymbol() {
    return symbolsList.SelectedItem();
}
```

## Complete Trading Panel Example

```mql5
//+------------------------------------------------------------------+
//| Interactive Trading Panel                                        |
//+------------------------------------------------------------------+
#property strict
#property indicator_chart_window

#include <Controls/Dialog.mqh>
#include <Controls/Button.mqh>
#include <Controls/Label.mqh>
#include <Controls/Edit.mqh>
#include <Controls/CheckBox.mqh>

// Input parameters
input int InputMagicNumber = 12345;
input color InputBuyColor = clrLime;
input color InputSellColor = clrRed;

// Global objects
CAppDialog *panel;
CLabel *priceLabel, *balanceLabel, *equityLabel;
CButton *buyButton, *sellButton, *closeAllButton;
CEdit *lotSizeEdit, *stopLossEdit, *takeProfitEdit;
CCheckBox *trailCheck;

// Trade class
#include <Trade/Trade.mqh>
CTrade trade;

//+------------------------------------------------------------------+
//| Create panel controls                                            |
//+------------------------------------------------------------------+
void CreatePanel() {
    panel = new CAppDialog();
    panel.Caption("Trading Panel");
    panel.BackColor(clrWhite);

    if(!panel.Create(0, "TradingPanel", 0, 20, 20, 280, 320)) {
        delete panel;
        return;
    }

    // Price label
    priceLabel = new CLabel();
    priceLabel.Create(0, "PriceLabel", 20, 20, 240, 20);
    priceLabel.FontSize(12);
    priceLabel.Color(clrBlack);
    priceLabel.Text("Price: 0.00000");
    panel.Add(priceLabel);

    // Balance label
    balanceLabel = new CLabel();
    balanceLabel.Create(0, "BalanceLabel", 20, 45, 240, 20);
    balanceLabel.Text("Balance: $0.00");
    panel.Add(balanceLabel);

    // Equity label
    equityLabel = new CLabel();
    equityLabel.Create(0, "EquityLabel", 20, 70, 240, 20);
    equityLabel.Text("Equity: $0.00");
    panel.Add(equityLabel);

    // Lot size edit
    lotSizeEdit = new CEdit();
    lotSizeEdit.Create(0, "LotSizeEdit", 20, 100, 100, 20);
    lotSizeEdit.Text("0.1");
    panel.Add(lotSizeEdit);

    // Stop loss edit
    stopLossEdit = new CEdit();
    stopLossEdit.Create(0, "StopLossEdit", 140, 100, 100, 20);
    stopLossEdit.Text("50");
    panel.Add(stopLossEdit);

    // Take profit edit
    takeProfitEdit = new CEdit();
    takeProfitEdit.Create(0, "TakeProfitEdit", 20, 130, 100, 20);
    takeProfitEdit.Text("100");
    panel.Add(takeProfitEdit);

    // Trailing stop checkbox
    trailCheck = new CCheckBox();
    trailCheck.Create(0, "TrailCheck", 140, 130, 100, 20);
    trailCheck.Text("Trailing");
    panel.Add(trailCheck);

    // Buy button
    buyButton = new CButton();
    buyButton.Create(0, "BuyButton", 20, 160, 110, 35);
    buyButton.Text("BUY");
    buyButton.Color(clrWhite);
    buyButton.ColorBackground(InputBuyColor);
    buyButton.FontSize(12);
    buyButton.FontFlags(FW_BOLD);
    panel.Add(buyButton);

    // Sell button
    sellButton = new CButton();
    sellButton.Create(0, "SellButton", 140, 160, 110, 35);
    sellButton.Text("SELL");
    sellButton.Color(clrWhite);
    sellButton.ColorBackground(InputSellColor);
    sellButton.FontSize(12);
    sellButton.FontFlags(FW_BOLD);
    panel.Add(sellButton);

    // Close all button
    closeAllButton = new CButton();
    closeAllButton.Create(0, "CloseAllButton", 20, 205, 230, 30);
    closeAllButton.Text("Close All Positions");
    closeAllButton.ColorBackground(clrGray);
    closeAllButton.Color(clrWhite);
    panel.Add(closeAllButton);

    // Show panel
    panel.Run();
}

//+------------------------------------------------------------------+
//| Update panel information                                         |
//+------------------------------------------------------------------+
void UpdatePanel() {
    double bid = SymbolInfoDouble(Symbol(), SYMBOL_BID);
    double balance = AccountInfoDouble(ACCOUNT_BALANCE);
    double equity = AccountInfoDouble(ACCOUNT_EQUITY);

    priceLabel.Text("Price: " + DoubleToString(bid, 5));
    balanceLabel.Text("Balance: $" + DoubleToString(balance, 2));
    equityLabel.Text("Equity: $" + DoubleToString(equity, 2));
}

//+------------------------------------------------------------------+
//| Execute buy trade                                                |
//+------------------------------------------------------------------+
void ExecuteBuy() {
    double lots = StringToDouble(lotSizeEdit.Text());
    double sl = StringToDouble(stopLossEdit.Text());
    double tp = StringToDouble(takeProfitEdit.Text());

    trade.SetExpertMagicNumber(InputMagicNumber);

    double ask = SymbolInfoDouble(Symbol(), SYMBOL_ASK);
    double stopLoss = sl > 0 ? ask - sl * Point() : 0;
    double takeProfit = tp > 0 ? ask + tp * Point() : 0;

    if(trade.Buy(lots, Symbol(), ask, stopLoss, takeProfit, "Panel Buy")) {
        Print("Buy order executed");
    }
}

//+------------------------------------------------------------------+
//| Execute sell trade                                               |
//+------------------------------------------------------------------+
void ExecuteSell() {
    double lots = StringToDouble(lotSizeEdit.Text());
    double sl = StringToDouble(stopLossEdit.Text());
    double tp = StringToDouble(takeProfitEdit.Text());

    trade.SetExpertMagicNumber(InputMagicNumber);

    double bid = SymbolInfoDouble(Symbol(), SYMBOL_BID);
    double stopLoss = sl > 0 ? bid + sl * Point() : 0;
    double takeProfit = tp > 0 ? bid - tp * Point() : 0;

    if(trade.Sell(lots, Symbol(), bid, stopLoss, takeProfit, "Panel Sell")) {
        Print("Sell order executed");
    }
}

//+------------------------------------------------------------------+
//| Close all positions                                              |
//+------------------------------------------------------------------+
void CloseAllPositions() {
    for(int i = PositionsTotal() - 1; i >= 0; i--) {
        if(PositionSelectByTicket(PositionGetTicket(i))) {
            if(PositionGetInteger(POSITION_MAGIC) == InputMagicNumber) {
                ulong ticket = PositionGetInteger(POSITION_TICKET);
                trade.PositionClose(ticket);
            }
        }
    }
}

//+------------------------------------------------------------------+
//| Event handler                                                    |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam) {
    if(id == CHARTEVENT_CUSTOM + 1) {
        if(lparam == buyButton.Id()) {
            ExecuteBuy();
        }
        else if(lparam == sellButton.Id()) {
            ExecuteSell();
        }
        else if(lparam == closeAllButton.Id()) {
            CloseAllPositions();
        }
    }
}

//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
int OnInit() {
    trade.SetDeviationInPoints(10);
    CreatePanel();
    return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Deinitialization                                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason) {
    delete priceLabel;
    delete balanceLabel;
    delete equityLabel;
    delete buyButton;
    delete sellButton;
    delete closeAllButton;
    delete lotSizeEdit;
    delete stopLossEdit;
    delete takeProfitEdit;
    delete trailCheck;
    delete panel;
}

//+------------------------------------------------------------------+
//| Tick handler                                                     |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[]) {

    UpdatePanel();
    return rates_total;
}
```

## Best Practices

1. **Always delete objects** in OnDeinit to prevent memory leaks
2. **Use meaningful names** for controls
3. **Validate input** from edit boxes before trading
4. **Update labels** regularly to show current data
5. **Handle events properly** using OnChartEvent
6. **Position carefully** to avoid chart overlap
7. **Use consistent styling** (colors, fonts)

## See Also

- [Graphics](graphics.md) - Custom drawing
- [Chart Objects](chart_objects.md) - Chart-based UI
- [Events](runtime.md) - Event handling
