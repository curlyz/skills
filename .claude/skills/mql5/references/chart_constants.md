# Chart Constants

**Source:** https://www.mql5.com/en/docs/constants/chartconstants
**Last Updated:** 2025-02-01
**Priority:** P3 (Enhancement)
**Category:** Constants

---

## Table of Contents

1. [Overview](#overview)
2. [Chart Timeframes](#chart-timeframes)
3. [Chart Positioning](#chart-positioning)
4. [Chart Representation](#chart-representation)
5. [Chart Event Types](#chart-event-types)
6. [Chart Properties](#chart-properties)
7. [Usage Examples](#usage-examples)
8. [See Also](#see-also)

---

## Overview

Chart constants in MQL5 are used for working with price charts, including:
- **Timeframe constants** - predefined time periods for charts
- **Positioning constants** - chart navigation positions
- **Chart mode constants** - visual representation (bars, candles, lines)
- **Volume mode constants** - volume display options
- **Chart event constants** - chart event identifiers
- **Chart properties** - configurable chart settings

These constants are used with functions like `ChartOpen()`, `ChartSetInteger()`, `ChartNavigate()`, and in chart event handlers.

---

## Chart Timeframes

### ENUM_TIMEFRAMES

All predefined timeframes of charts have unique identifiers. The `PERIOD_CURRENT` identifier means the current period of the chart at which an MQL5 program is running.

| Constant | Value | Description |
|----------|-------|-------------|
| PERIOD_CURRENT | 0 | Current timeframe (the chart the program is running on) |
| PERIOD_M1 | 1 | 1 minute |
| PERIOD_M2 | 2 | 2 minutes |
| PERIOD_M3 | 3 | 3 minutes |
| PERIOD_M4 | 4 | 4 minutes |
| PERIOD_M5 | 5 | 5 minutes |
| PERIOD_M6 | 6 | 6 minutes |
| PERIOD_M10 | 10 | 10 minutes |
| PERIOD_M12 | 12 | 12 minutes |
| PERIOD_M15 | 15 | 15 minutes |
| PERIOD_M20 | 20 | 20 minutes |
| PERIOD_M30 | 30 | 30 minutes |
| PERIOD_H1 | 60 | 1 hour |
| PERIOD_H2 | 120 | 2 hours |
| PERIOD_H3 | 180 | 3 hours |
| PERIOD_H4 | 240 | 4 hours |
| PERIOD_H6 | 360 | 6 hours |
| PERIOD_H8 | 480 | 8 hours |
| PERIOD_H12 | 720 | 12 hours |
| PERIOD_D1 | 1440 | 1 day |
| PERIOD_W1 | 10080 | 1 week |
| PERIOD_MN1 | 43200 | 1 month |

### Timeframe Usage Examples

```mql5
// Get current chart timeframe
ENUM_TIMEFRAMES currentPeriod = (ENUM_TIMEFRAMES)Period();

// Open a new chart with specific timeframe
long chartHandle = ChartOpen("EURUSD", PERIOD_H4);

// Set timeframe for an existing chart
ChartSetSymbolPeriod(0, "GBPUSD", PERIOD_D1);

// Check if timeframe is H1 or higher
bool isHighTimeframe = (Period() >= PERIOD_H1);

// Get timeframe in seconds
int seconds = PeriodSeconds(PERIOD_H4);  // Returns 14400
```

### Timeframe Value Conversion

```mql5
// Convert timeframe to minutes
int TimeframeToMinutes(ENUM_TIMEFRAMES period)
{
   return PeriodSeconds(period) / 60;
}

// Convert timeframe to string
string TimeframeToString(ENUM_TIMEFRAMES period)
{
   switch(period)
   {
      case PERIOD_M1:  return "M1";
      case PERIOD_M5:  return "M5";
      case PERIOD_M15: return "M15";
      case PERIOD_M30: return "M30";
      case PERIOD_H1:  return "H1";
      case PERIOD_H4:  return "H4";
      case PERIOD_D1:  return "D1";
      case PERIOD_W1:  return "W1";
      case PERIOD_MN1: return "MN";
      default:        return "Unknown";
   }
}
```

---

## Chart Positioning

### ENUM_CHART_POSITION

Three identifiers from the `ENUM_CHART_POSITION` list are the possible values of the `position` parameter for the `ChartNavigate()` function.

| Constant | Description |
|----------|-------------|
| CHART_BEGIN | Chart beginning (the oldest prices) |
| CHART_CURRENT_POS | Current position |
| CHART_END | Chart end (the latest prices) |

### Chart Navigation Examples

```mql5
// Navigate to the beginning of chart history
ChartNavigate(0, CHART_BEGIN, 0);

// Navigate to the current position (reset view)
ChartNavigate(0, CHART_CURRENT_POS, 0);

// Navigate to the end (latest prices)
ChartNavigate(0, CHART_END, 0);

// Navigate 150 bars from the end
ChartNavigate(chartHandle, CHART_END, 150);

// Scroll back 100 bars from current position
ChartNavigate(0, CHART_CURRENT_POS, 100);
```

### Chart Navigation Function

```mql5
// Function to scroll chart by specified number of bars
bool ScrollChartBars(long chartID, int barsCount)
{
   if(barsCount > 0)
   {
      // Scroll forward (towards current prices)
      return ChartNavigate(chartID, CHART_END, barsCount);
   }
   else if(barsCount < 0)
   {
      // Scroll backward (towards older prices)
      return ChartNavigate(chartID, CHART_CURRENT_POS, MathAbs(barsCount));
   }
   else
   {
      // Go to current position
      return ChartNavigate(chartID, CHART_CURRENT_POS, 0);
   }
}
```

---

## Chart Representation

### ENUM_CHART_MODE

Price charts can be displayed in three ways. The specific way of displaying the price chart is set by the function `ChartSetInteger(chart_handle, CHART_MODE, chart_mode)`.

| Constant | Description |
|----------|-------------|
| CHART_BARS | Display as a sequence of bars |
| CHART_CANDLES | Display as Japanese candlesticks |
| CHART_LINE | Display as a line drawn by Close prices |

### ENUM_CHART_VOLUME_MODE

To specify the mode of displaying volumes in the price chart, the function `ChartSetInteger(chart_handle, CHART_SHOW_VOLUMES, volume_mode)` is used.

| Constant | Description |
|----------|-------------|
| CHART_VOLUME_HIDE | Volumes are not shown |
| CHART_VOLUME_TICK | Tick volumes |
| CHART_VOLUME_REAL | Trade volumes (if available) |

### Chart Mode Examples

```mql5
// Set chart display mode
void SetChartDisplay(long chartID, ENUM_CHART_MODE mode)
{
   ChartSetInteger(chartID, CHART_MODE, mode);
   ChartRedraw(chartID);
}

// Example: Display as candlesticks
SetChartDisplay(0, CHART_CANDLES);

// Example: Display as bars
SetChartDisplay(0, CHART_BARS);

// Example: Display as line
SetChartDisplay(0, CHART_LINE);
```

### Volume Display Examples

```mql5
// Enable tick volume display
ChartSetInteger(0, CHART_SHOW_VOLUMES, CHART_VOLUME_TICK);

// Enable real volume display (if available)
ChartSetInteger(0, CHART_SHOW_VOLUMES, CHART_VOLUME_REAL);

// Hide volumes
ChartSetInteger(0, CHART_SHOW_VOLUMES, CHART_VOLUME_HIDE);

// Toggle volume display
void ToggleVolumeDisplay(long chartID)
{
   long currentMode = ChartGetInteger(chartID, CHART_SHOW_VOLUMES);
   long newMode = (currentMode == CHART_VOLUME_HIDE) ? CHART_VOLUME_TICK : CHART_VOLUME_HIDE;
   ChartSetInteger(chartID, CHART_SHOW_VOLUMES, newMode);
}
```

### Complete Chart Setup Example

```mql5
// Configure chart appearance
void ConfigureChart(long chartID)
{
   // Disable autoscroll
   ChartSetInteger(chartID, CHART_AUTOSCROLL, false);

   // Enable chart shift (right margin)
   ChartSetInteger(chartID, CHART_SHIFT, true);

   // Display as candlesticks
   ChartSetInteger(chartID, CHART_MODE, CHART_CANDLES);

   // Show tick volumes
   ChartSetInteger(chartID, CHART_SHOW_VOLUMES, CHART_VOLUME_TICK);

   // Show bid price line
   ChartSetInteger(chartID, CHART_SHOW_BID_LINE, true);

   // Show ask price line
   ChartSetInteger(chartID, CHART_SHOW_ASK_LINE, true);

   // Show last price line
   ChartSetInteger(chartID, CHART_SHOW_LAST_LINE, true);

   // Show OHLC values
   ChartSetInteger(chartID, CHART_SHOW_OHLC, true);

   // Redraw chart
   ChartRedraw(chartID);
}
```

---

## Chart Event Types

### ENUM_CHART_EVENT

Chart events are sent to the `OnChartEvent()` handler function. Common chart events include:

| Constant | Value | Description |
|----------|-------|-------------|
| CHARTEVENT_CUSTOM | 1000 | ID of the custom event (custom event IDs start from this value) |
| CHARTEVENT_KEYDOWN | 0 | Key press event (keyboard key is pressed) |
| CHARTEVENT_MOUSE_MOVE | 1 | Mouse move event (mouse cursor moves over chart) |
| CHARTEVENT_OBJECT_CREATE | 2 | Object creation event (graphical object created) |
| CHARTEVENT_OBJECT_CHANGE | 3 | Object change event (object properties changed via dialog) |
| CHARTEVENT_OBJECT_DELETE | 4 | Object deletion event (object deleted) |
| CHARTEVENT_CLICK | 5 | Mouse click event on chart |
| CHARTEVENT_OBJECT_CLICK | 6 | Mouse click event on graphical object |
| CHARTEVENT_OBJECT_DRAG | 7 | Object drag event (object dragged with mouse) |
| CHARTEVENT_OBJECT_ENDEDIT | 8 | Text object edit event (text editing finished) |
| CHARTEVENT_CHART_CHANGE | 9 | Chart change event (chart properties changed) |
| CHARTEVENT_CUSTOM_LAST | 65535 | Last ID of the custom event |

### Chart Event Handling Example

```mql5
// Chart event handler
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
   switch(id)
   {
      // Keyboard key press
      case CHARTEVENT_KEYDOWN:
         OnKeyPress((int)lparam);
         break;

      // Mouse click on chart
      case CHARTEVENT_CLICK:
         OnChartClick((int)lparam, (int)dparam);
         break;

      // Object click
      case CHARTEVENT_OBJECT_CLICK:
         OnObjectClick(sparam);
         break;

      // Object creation
      case CHARTEVENT_OBJECT_CREATE:
         Print("Object created: ", sparam);
         break;

      // Object deletion
      case CHARTEVENT_OBJECT_DELETE:
         Print("Object deleted: ", sparam);
         break;

      // Chart changed
      case CHARTEVENT_CHART_CHANGE:
         OnChartChanged();
         break;

      // Custom event
      case CHARTEVENT_CUSTOM:
         OnCustomEvent((int)lparam, dparam, sparam);
         break;
   }
}
```

### Mouse Event Handling

```mql5
// Mouse click coordinates
void OnChartClick(int x, int y)
{
   Print("Chart clicked at X=", x, " Y=", y);

   // Convert to time and price
   datetime time;
   double price;
   int subWindow;

   if(ChartXYToTimePrice(0, x, y, subWindow, time, price))
   {
      Print("Time=", time, " Price=", price, " Window=", subWindow);
   }
}

// Mouse move tracking
void OnMouseMove(int x, int y, int flags)
{
   static int lastX = 0, lastY = 0;

   if(x != lastX || y != lastY)
   {
      // Track mouse movement
      lastX = x;
      lastY = y;

      // Show cursor info in comment
      Comment("Cursor: X=", x, " Y=", y);
   }
}
```

### Object Click Handling

```mql5
// Handle object click
void OnObjectClick(string objectName)
{
   Print("Object clicked: ", objectName);

   // Check object type
   long objectType = ObjectGetInteger(0, objectName, OBJPROP_TYPE);

   switch(objectType)
   {
      case OBJ_BUTTON:
         OnButtonClick(objectName);
         break;

      case OBJ_EDIT:
         OnEditClick(objectName);
         break;

      case OBJ_HLINE:
         OnHLineClick(objectName);
         break;

      default:
         Print("Unknown object type: ", objectType);
   }
}

// Button click handler
void OnButtonClick(string buttonName)
{
   Print("Button clicked: ", buttonName);

   // Change button color
   color currentColor = (color)ObjectGetInteger(0, buttonName, OBJPROP_COLOR);
   color newColor = (currentColor == clrBlue) ? clrRed : clrBlue;
   ObjectSetInteger(0, buttonName, OBJPROP_COLOR, newColor);
}
```

---

## Chart Properties

### Key Chart Properties

Chart properties can be retrieved using `ChartGetInteger()`, `ChartGetDouble()`, and `ChartGetString()`, and set using `ChartSetInteger()`, `ChartSetDouble()`, and `ChartSetString()`.

#### Common Integer Properties

| Property | Type | Description |
|----------|------|-------------|
| CHART_MODE | int | Chart display mode (bars, candles, line) |
| CHART_FOREGROUND | bool | Price chart in the foreground |
| CHART_AUTOSCROLL | bool | Auto scroll from the right edge of the chart |
| CHART_SHIFT | bool | Indent of the right edge |
| CHART_SHOW_OHLC | bool | Show OHLC values in the left upper corner |
| CHART_SHOW_BID_LINE | bool | Show Bid price line |
| CHART_SHOW_ASK_LINE | bool | Show Ask price line |
| CHART_SHOW_LAST_LINE | bool | Show Last price line |
| CHART_SHOW_VOLUMES | int | Volume display mode |
| CHART_SHOW_OBJECT_DESCR | bool | Show object descriptions |
| CHART_VISIBLE_BARS | int | Number of visible bars on chart |
| CHART_WINDOWS_TOTAL | int | Number of chart windows (including subwindows) |
| CHART_WINDOW_IS_VISIBLE | bool | Visibility of subwindow |
| CHART_WIDTH_IN_BARS | int | Chart width in bars |
| CHART_HEIGHT_IN_PIXELS | int | Chart height in pixels |

#### Common Double Properties

| Property | Type | Description |
|----------|------|-------------|
| CHART_SHIFT_SIZE | double | Shift size of the right edge in bars |
| CHART_FIXED_MAX | double | Fixed chart maximum |
| CHART_FIXED_MIN | double | Fixed chart minimum |
| CHART_POINTS_PER_BAR | double | Points per bar scaling |
| CHART_PRICE_MAX | double | Chart maximum price |
| CHART_PRICE_MIN | double | Chart minimum price |

#### Common String Properties

| Property | Type | Description |
|----------|------|-------------|
| CHART_SYMBOL | string | Chart symbol |
| CHART_COMMENT | string | Chart comment text |

### Chart Property Examples

```mql5
// Get chart information
void GetChartInfo()
{
   // Get symbol
   string symbol = ChartGetString(0, CHART_SYMBOL);
   Print("Chart Symbol: ", symbol);

   // Get timeframe
   ENUM_TIMEFRAMES period = (ENUM_TIMEFRAMES)Period();
   Print("Chart Period: ", PeriodSeconds(period), " seconds");

   // Get visible bars count
   int visibleBars = (int)ChartGetInteger(0, CHART_VISIBLE_BARS);
   Print("Visible Bars: ", visibleBars);

   // Get chart size
   int chartWidth = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   int chartHeight = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   Print("Chart Size: ", chartWidth, "x", chartHeight);

   // Get price range
   double priceMax = ChartGetDouble(0, CHART_PRICE_MAX);
   double priceMin = ChartGetDouble(0, CHART_PRICE_MIN);
   Print("Price Range: ", priceMin, " - ", priceMax);
}
```

### Setting Chart Properties

```mql5
// Configure chart visualization
void SetupChartAppearance(long chartID)
{
   // Set chart mode to candlesticks
   ChartSetInteger(chartID, CHART_MODE, CHART_CANDLES);

   // Enable OHLC display
   ChartSetInteger(chartID, CHART_SHOW_OHLC, true);

   // Show price lines
   ChartSetInteger(chartID, CHART_SHOW_BID_LINE, true);
   ChartSetInteger(chartID, CHART_SHOW_ASK_LINE, true);
   ChartSetInteger(chartID, CHART_SHOW_LAST_LINE, true);

   // Disable autoscroll for manual navigation
   ChartSetInteger(chartID, CHART_AUTOSCROLL, false);
   ChartSetInteger(chartID, CHART_SHIFT, true);

   // Set shift size (10% of visible bars)
   int visibleBars = (int)ChartGetInteger(chartID, CHART_VISIBLE_BARS);
   ChartSetDouble(chartID, CHART_SHIFT_SIZE, visibleBars * 0.1);

   // Redraw
   ChartRedraw(chartID);
}
```

### Chart Scaling

```mql5
// Set chart scaling (zoom)
void SetChartZoom(long chartID, int zoomLevel)
{
   // Valid zoom levels are typically 0-5
   if(zoomLevel < 0) zoomLevel = 0;
   if(zoomLevel > 5) zoomLevel = 5;

   ChartSetInteger(chartID, CHART_SCALE, zoomLevel);
   ChartRedraw(chartID);
}

// Zoom in
void ZoomIn(long chartID)
{
   int currentZoom = (int)ChartGetInteger(chartID, CHART_SCALE);
   SetChartZoom(chartID, currentZoom + 1);
}

// Zoom out
void ZoomOut(long chartID)
{
   int currentZoom = (int)ChartGetInteger(chartID, CHART_SCALE);
   SetChartZoom(chartID, currentZoom - 1);
}
```

---

## Usage Examples

### Example 1: Create and Configure Chart

```mql5
// Create a new chart with specific settings
long CreateCustomChart(string symbol, ENUM_TIMEFRAMES period)
{
   // Open chart
   long chartHandle = ChartOpen(symbol, period);

   if(chartHandle == 0)
   {
      Print("Failed to open chart for ", symbol);
      return 0;
   }

   // Configure chart
   ChartSetInteger(chartHandle, CHART_MODE, CHART_CANDLES);
   ChartSetInteger(chartHandle, CHART_SHOW_VOLUMES, CHART_VOLUME_TICK);
   ChartSetInteger(chartHandle, CHART_SHOW_OHLC, true);
   ChartSetInteger(chartHandle, CHART_AUTOSCROLL, false);
   ChartSetInteger(chartHandle, CHART_SHIFT, true);

   // Set zoom level
   ChartSetInteger(chartHandle, CHART_SCALE, 4);

   // Navigate to beginning of history
   ChartNavigate(chartHandle, CHART_BEGIN, 0);

   // Redraw
   ChartRedraw(chartHandle);

   return chartHandle;
}
```

### Example 2: Chart Indicator Display

```mql5
// Create chart with indicators
void CreateIndicatorChart(string symbol)
{
   long chartHandle = ChartOpen(symbol, PERIOD_H4);
   if(chartHandle == 0) return;

   // Configure chart
   ChartSetInteger(chartHandle, CHART_MODE, CHART_CANDLES);
   ChartSetInteger(chartHandle, CHART_SHOW_OHLC, true);
   ChartSetInteger(chartHandle, CHART_SHOW_VOLUMES, CHART_VOLUME_TICK);

   // Add moving average indicator
   int maHandle = iMA(symbol, PERIOD_H4, 20, 0, MODE_SMA, PRICE_CLOSE);
   if(maHandle != INVALID_HANDLE)
   {
      IndicatorSetString(INDICATOR_SHORTNAME, "MA(20)");
      ChartIndicatorAdd(chartHandle, 0, maHandle);
   }

   ChartRedraw(chartHandle);
}
```

### Example 3: Chart Screenshot

```mql5
// Take chart screenshot
bool TakeChartScreenshot(long chartID, string filename)
{
   // Get chart dimensions
   int width = (int)ChartGetInteger(chartID, CHART_WIDTH_IN_PIXELS);
   int height = (int)ChartGetInteger(chartID, CHART_HEIGHT_IN_PIXELS);

   // Take screenshot
   return ChartScreenShot(chartID, filename, width, height);
}

// Example usage
void OnTick()
{
   static int lastDay = -1;
   MqlDateTime time;
   TimeToStruct(TimeCurrent(), time);

   // Take screenshot at the start of each day
   if(time.day != lastDay)
   {
      lastDay = time.day;

      string filename = "screenshots/" + _Symbol +
                       "_" + IntegerToString(time.year) +
                       "_" + IntegerToString(time.mon) +
                       "_" + IntegerToString(time.day) + ".gif";

      TakeChartScreenshot(0, filename);
   }
}
```

### Example 4: Multi-Chart Monitoring

```mql5
// Monitor multiple charts
void MonitorMultipleCharts(string &symbols[], int count)
{
   for(int i = 0; i < count; i++)
   {
      string symbol = symbols[i];

      // Check if chart exists
      long chartHandle = ChartOpen(symbol, PERIOD_H1);

      if(chartHandle != 0)
      {
         // Get current price
         double bid = SymbolInfoDouble(symbol, SYMBOL_BID);

         // Set chart comment
         ChartSetString(chartHandle, CHART_COMMENT,
                      "Price: " + DoubleToString(bid, Digits));

         // Redraw
         ChartRedraw(chartHandle);
      }
   }
}
```

### Example 5: Chart Object with Embedded Chart

```mql5
// Create chart object (OBJ_CHART)
long CreateChartObject(string name, int x, int y, int width, int height)
{
   // Create chart object
   if(!ObjectCreate(0, name, OBJ_CHART, 0, 0, 0))
   {
      Print("Failed to create chart object");
      return 0;
   }

   // Set position and size
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, width);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, height);

   // Set symbol and period
   ObjectSetString(0, name, OBJPROP_SYMBOL, "EURUSD");
   ObjectSetInteger(0, name, OBJPROP_PERIOD, PERIOD_M15);

   // Set scale
   ObjectSetDouble(0, name, OBJPROP_SCALE, 3);

   // Disable selection
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);

   // Get chart ID
   long chartID = ObjectGetInteger(0, name, OBJPROP_CHART_ID);

   return chartID;
}
```

### Example 6: Chart Event Custom Notification

```mql5
// Send custom chart event
void SendCustomEvent(long chartID, int eventID, long lparam, double dparam, string sparam)
{
   if(chartID == 0) chartID = ChartID();
   EventChartCustom(chartID, eventID, lparam, dparam, sparam);
}

// Usage example
void OnTick()
{
   static double lastPrice = 0;
   double currentPrice = SymbolInfoDouble(_Symbol, SYMBOL_BID);

   // Notify if price changes significantly
   if(lastPrice > 0 && MathAbs(currentPrice - lastPrice) > 0.0050)
   {
      SendCustomEvent(0, 1001, 0, currentPrice,
                     "Significant price change on " + _Symbol);
   }

   lastPrice = currentPrice;
}

// Handle custom event
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
   if(id == CHARTEVENT_CUSTOM)
   {
      Print("Custom Event: ", sparam, " Price: ", dparam);
   }
}
```

---

## See Also

- [Chart Operations](chart_operations.md) - Chart manipulation functions
- [Object Functions](object_functions.md) - Graphical object management
- [Chart Properties](chart_operations.md) - Complete chart property reference
- [Timeseries Functions](timeseries_functions.md) - Price data access
- [Event Handling](event_handling.md) - Chart event handling
- [Chart Operations](chart_operations.md) - Chart operations overview

---

## External Resources

### Official Documentation

- [Chart Constants - Overview](https://www.mql5.com/en/docs/constants/chartconstants) - Main chart constants page
- [Chart Timeframes](https://www.mql5.com/en/docs/constants/chartconstants/enum_timeframes) - Timeframe enumerations
- [Positioning Constants](https://www.mql5.com/en/docs/constants/chartconstants/enum_chart_position) - Chart positioning
- [Chart Representation](https://www.mql5.com/en/docs/constants/chartconstants/chart_view) - Chart display modes
- [Chart Properties](https://www.mql5.com/en/docs/constants/chartconstants/charts_samples) - Chart property examples

### Related Documentation

- [Types of Chart Events](https://www.mql5.com/en/docs/constants/chartconstants/enums_chart_event) - Chart event identifiers
- [Chart Properties](https://www.mql5.com/en/docs/constants/chartconstants/charts_samples) - Working with chart properties

---

**Last Updated:** 2025-02-01
**Total Constants Documented:** 50+
**Total Sections:** 8

---

## Notes

- Timeframe constants are used with chart functions and indicator calculations
- CHART_CURRENT represents the current chart timeframe dynamically
- Positioning constants control chart navigation and scrolling
- Chart mode constants determine visual representation (bars, candles, lines)
- Volume modes control how trading volume is displayed
- Chart events are handled in OnChartEvent() function
- Always redraw charts after changing properties with ChartRedraw()
