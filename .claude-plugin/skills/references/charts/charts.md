# MQL5 Charts Reference

## Overview

MQL5 provides comprehensive chart operations for managing chart windows, properties, and visualization. Chart property functions (`ChartSetInteger`, `ChartSetDouble`, `ChartSetString`) are **asynchronous** - they send commands to the chart's event queue. Changes are implemented when the queue is processed.

### Important Notes

- **Asynchronous Operations**: `ChartSet*` functions don't immediately update the chart
- **Force Redraw**: Use `ChartRedraw()` to force immediate chart updates
- **Chart Identifier**: Most functions require a `chart_id` parameter (0 = current chart)
- **Multiple Charts**: Terminal can manage up to `CHARTS_MAX` charts simultaneously

## Chart Operations Functions

### Chart Identification

#### `ChartID()`
Returns the ID of the current chart.

```cpp
long ChartID();
```

**Returns**: Chart identifier (long)

**Example**:
```cpp
long currentChart = ChartID();
Print("Current chart ID: ", currentChart);
```

#### `ChartFirst()`
Returns the ID of the first chart in the terminal.

```cpp
long ChartFirst();
```

**Returns**: First chart identifier

#### `ChartNext()`
Returns the chart ID next to the specified one.

```cpp
long ChartNext(long chart_id);
```

**Parameters**:
- `chart_id`: Chart identifier

**Returns**: Next chart identifier, or -1 if no more charts

**Example**: Iterate through all open charts
```cpp
long chart = ChartFirst();
int i = 0;

while(chart >= 0 && i < CHARTS_MAX) {
    PrintFormat("Chart[%d] ID: %I64d, Symbol: %s",
                i, chart, ChartSymbol(chart));
    chart = ChartNext(chart);
    i++;
}
```

---

### Chart Opening and Closing

#### `ChartOpen()`
Opens a new chart with the specified symbol and period.

```cpp
long ChartOpen(string symbol, ENUM_TIMEFRAMES period);
```

**Parameters**:
- `symbol`: Symbol name (e.g., "EURUSD")
- `period`: Chart period (ENUM_TIMEFRAMES)

**Returns**: Chart identifier if successful, 0 on failure

**Example**:
```cpp
long newChart = ChartOpen("GBPUSD", PERIOD_H1);
if(newChart > 0) {
    Print("Chart opened successfully, ID: ", newChart);
}
```

#### `ChartClose()`
Closes the specified chart.

```cpp
bool ChartClose(long chart_id=0);
```

**Parameters**:
- `chart_id`: Chart identifier (0 = current chart)

**Returns**: true if successful

**Example**:
```cpp
if(ChartClose(chartID)) {
    Print("Chart closed successfully");
}
```

---

### Chart Information

#### `ChartSymbol()`
Returns the symbol name of the specified chart.

```cpp
string ChartSymbol(long chart_id=0);
```

**Parameters**:
- `chart_id`: Chart identifier (0 = current chart)

**Returns**: Symbol name string

#### `ChartPeriod()`
Returns the timeframe of the specified chart.

```cpp
ENUM_TIMEFRAMES ChartPeriod(long chart_id=0);
```

**Parameters**:
- `chart_id`: Chart identifier (0 = current chart)

**Returns**: Chart timeframe

**Example**:
```cpp
string symbol = ChartSymbol();
ENUM_TIMEFRAMES period = ChartPeriod();
Print("Chart: ", symbol, " Period: ", EnumToString(period));
```

---

### Chart Navigation

#### `ChartNavigate()`
Performs a shift of the chart by the specified number of bars.

```cpp
bool ChartNavigate(long chart_id, ENUM_CHART_POSITION position, int shift=0);
```

**Parameters**:
- `chart_id`: Chart identifier
- `position`: Position to shift from (ENUM_CHART_POSITION)
  - `CHART_BEGIN` - Chart beginning
  - `CHART_CURRENT_POS` - Current position
  - `CHART_END` - Chart end
- `shift`: Number of bars to shift (positive = right, negative = left)

**Returns**: true if successful

**Example**:
```cpp
// Navigate to end of chart
ChartNavigate(0, CHART_END);

// Shift 50 bars from beginning
ChartNavigate(0, CHART_BEGIN, 50);
```

---

### Chart Redrawing

#### `ChartRedraw()`
Forces an immediate redraw of the specified chart.

```cpp
void ChartRedraw(long chart_id=0);
```

**Parameters**:
- `chart_id`: Chart identifier (0 = current chart)

**Usage**: Call this after creating objects or modifying chart properties when you need immediate visual feedback.

---

### Chart Properties

#### Chart Property Getters

```cpp
// Get double property
double ChartGetDouble(long chart_id, ENUM_CHART_PROPERTY_DOUBLE prop_id, int sub_window=0);

// Get integer property
long ChartGetInteger(long chart_id, ENUM_CHART_PROPERTY_INTEGER prop_id, int sub_window=0);

// Get string property
string ChartGetString(long chart_id, ENUM_CHART_PROPERTY_STRING prop_id);
```

#### Chart Property Setters (Asynchronous)

```cpp
// Set double property
bool ChartSetDouble(long chart_id, ENUM_CHART_PROPERTY_DOUBLE prop_id, double value);

// Set integer property
bool ChartSetInteger(long chart_id, ENUM_CHART_PROPERTY_INTEGER prop_id, long value);

// Set string property
bool ChartSetString(long chart_id, ENUM_CHART_PROPERTY_STRING prop_id, string value);
```

**Common Properties**:
- `CHART_SHOW` - Chart visibility
- `CHART_MODE` - Chart mode (bars, candles, line)
- `CHART_SCALE` - Chart scale
- `CHART_FOREGROUND` - Chart foreground mode

**Example**:
```cpp
// Set chart mode to candlestick
ChartSetInteger(0, CHART_MODE, CHART_CANDLES);

// Enable foreground mode
ChartSetInteger(0, CHART_FOREGROUND, true);

// Force redraw to see changes
ChartRedraw();
```

---

### Chart Templates

#### `ChartApplyTemplate()`
Applies a template to the chart.

```cpp
bool ChartApplyTemplate(long chart_id, string filename);
```

**Parameters**:
- `chart_id`: Chart identifier
- `filename`: Template filename (e.g., "MyTemplate.tpl")

**Returns**: true if successful

#### `ChartSaveTemplate()`
Saves current chart settings as a template.

```cpp
bool ChartSaveTemplate(long chart_id, string filename);
```

**Parameters**:
- `chart_id`: Chart identifier
- `filename`: Template filename

**Returns**: true if successful

---

### Chart Screenshots

#### `ChartScreenShot()`
Creates a screenshot of the chart.

```cpp
bool ChartScreenShot(long chart_id, string filename, int width, int height,
                     ENUM_ALIGN_MODE align_mode=ALIGN_RIGHT);
```

**Parameters**:
- `chart_id`: Chart identifier
- `filename`: Screenshot filename
- `width`: Image width
- `height`: Image height
- `align_mode`: Alignment mode

**Returns**: true if successful

**Example**:
```cpp
// Save 800x600 PNG screenshot
ChartScreenShot(0, "chart.png", 800, 600);
```

---

### Coordinate Conversion

#### `ChartTimePriceToXY()`
Converts time/price to X/Y pixel coordinates.

```cpp
bool ChartTimePriceToXY(long chart_id, int sub_window,
                        datetime time, double price,
                        int& x, int& y);
```

**Parameters**:
- `chart_id`: Chart identifier
- `sub_window`: Subwindow number (0 = main)
- `time`: Time coordinate
- `price`: Price coordinate
- `x`, `y`: Output variables for pixel coordinates

**Returns**: true if successful

#### `ChartXYToTimePrice()`
Converts X/Y pixel coordinates to time/price.

```cpp
bool ChartXYToTimePrice(long chart_id, int x, int y,
                        int& sub_window,
                        datetime& time, double& price);
```

**Parameters**:
- `chart_id`: Chart identifier
- `x`, `y`: Pixel coordinates
- `sub_window`: Output variable for subwindow number
- `time`, `price`: Output variables for time/price

**Returns**: true if successful

---

### Chart Indicators

#### `ChartIndicatorAdd()`
Adds an indicator to the chart.

```cpp
bool ChartIndicatorAdd(long chart_id, int sub_window,
                       int indicator_handle);
```

**Parameters**:
- `chart_id`: Chart identifier
- `sub_window`: Subwindow number
- `indicator_handle`: Indicator handle from `IndicatorCreate()`

**Returns**: true if successful

#### `ChartIndicatorDelete()`
Removes an indicator from the chart.

```cpp
bool ChartIndicatorDelete(long chart_id, int sub_window, string indicator_name);
```

#### `ChartIndicatorGet()`
Returns the handle of an indicator.

```cpp
int ChartIndicatorGet(long chart_id, int sub_window, string indicator_name);
```

#### `ChartIndicatorsTotal()`
Returns the number of indicators on the chart.

```cpp
int ChartIndicatorsTotal(long chart_id, int sub_window=0);
```

#### `ChartIndicatorName()`
Returns the name of an indicator by index.

```cpp
string ChartIndicatorName(long chart_id, int sub_window, int index);
```

---

### Chart Window Functions

#### `ChartWindowFind()`
Returns the subwindow number where an indicator is drawn.

```cpp
int ChartWindowFind(long chart_id, string indicator_shortname);
```

**Returns**: Subwindow number, or -1 if not found

---

### Drag-and-Drop Coordinates

When an Expert Advisor or script is dropped on a chart:

```cpp
// Get subwindow where dropped
int ChartWindowOnDropped();

// Get price coordinate where dropped
double ChartPriceOnDropped();

// Get time coordinate where dropped
datetime ChartTimeOnDropped();

// Get X coordinate where dropped
int ChartXOnDropped();

// Get Y coordinate where dropped
int ChartYOnDropped();
```

---

### Chart Symbol and Period Change

#### `ChartSetSymbolPeriod()`
Changes the symbol and period of a chart.

```cpp
bool ChartSetSymbolPeriod(long chart_id, string symbol, ENUM_TIMEFRAMES period);
```

**Parameters**:
- `chart_id`: Chart identifier
- `symbol`: New symbol name
- `period`: New timeframe

**Returns**: true if successful

---

## Complete Example: Chart Manager

```cpp
#property copyright "Chart Manager Example"
#property version   "1.00"

void OnStart() {
    // Get current chart info
    long currChart = ChartID();
    string symbol = ChartSymbol(currChart);
    ENUM_TIMEFRAMES period = ChartPeriod(currChart);

    Print("Current Chart: ", symbol, " Period: ", EnumToString(period));

    // Open new chart
    long newChart = ChartOpen("USDJPY", PERIOD_M15);
    if(newChart > 0) {
        Print("Opened USDJPY M15, ID: ", newChart);

        // Set properties
        ChartSetInteger(newChart, CHART_MODE, CHART_CANDLES);
        ChartSetInteger(newChart, CHART_SHOW_ASK_LINE, true);

        // Apply template if exists
        if(!ChartApplyTemplate(newChart, "default.tpl")) {
            Print("Template not applied, error: ", GetLastError());
        }

        // Force redraw
        ChartRedraw(newChart);

        // Wait 5 seconds
        Sleep(5000);

        // Close the chart
        ChartClose(newChart);
        Print("Chart closed");
    }

    // Navigate current chart
    ChartNavigate(0, CHART_END);
    ChartRedraw();
}
```

---

## Performance Best Practices

1. **Minimize Chart Operations**: Opening/closing charts is resource-intensive
2. **Use Redraw Sparingly**: Only call `ChartRedraw()` when necessary
3. **Batch Property Changes**: Set multiple properties before calling `ChartRedraw()`
4. **Check Chart Existence**: Verify chart_id is valid before operations
5. **Handle Asynchronous Operations**: Don't expect immediate visual updates

---

## Error Handling

```cpp
long chart = ChartOpen("INVALID", PERIOD_H1);
if(chart == 0) {
    int error = GetLastError();
    Print("Failed to open chart. Error: ", error);
    // Handle error
}
```

---

## See Also

- [Chart Objects](./chart_objects.md) - Graphical objects on charts
- [Constants](./constants.md) - Chart property enumerations
- [Chart Operations Official Docs](https://www.mql5.com/en/docs/chart_operations)
