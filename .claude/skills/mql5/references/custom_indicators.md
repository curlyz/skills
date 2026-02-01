# Custom Indicators

Custom indicators in MQL5 allow you to create your own technical analysis tools. This section covers the creation and usage of custom indicators.

## Table of Contents

- [Creating Custom Indicators](#creating-custom-indicators)
  - [Basic Structure](#basic-structure)
- [Indicator Properties](#indicator-properties)
  - [Display Settings](#display-settings)
  - [Plot Styles](#plot-styles)
  - [Colors](#colors)
  - [Line Width](#line-width)
  - [Style](#style)
- [Indicator Buffers](#indicator-buffers)
  - [SetIndexBuffer](#setindexbuffer)
  - [PlotIndexSetInteger](#plotindexsetinteger)
  - [PlotIndexSetDouble](#plotindexsetdouble)
  - [PlotIndexSetString](#plotindexsetstring)
- [Indicator Handles](#indicator-handles)
  - [iCustom](#icustom)
  - [IndicatorRelease](#indicatorrelease)
  - [IndicatorBuffers](#indicatorbuffers)
  - [CopyBufferValue](#copybuffervalue)
- [Drawing Styles](#drawing-styles)
  - [DRAW_LINE](#draw_line)
  - [DRAW_HISTOGRAM](#draw_histogram)
  - [DRAW_ARROW](#draw_arrow)
  - [DRAW_ZIGZAG](#draw_zigzag)
  - [DRAW_FILLING](#draw_filling)
  - [DRAW_BARS](#draw_bars)
  - [DRAW_CANDLES](#draw_candles)
- [Multi-Symbol Indicators](#multi-symbol-indicators)
- [Best Practices](#best-practices)

## Creating Custom Indicators

### Basic Structure

A custom indicator must contain the OnCalculate() function which is called on each tick or when new data arrives.

```mql5
#property indicator_chart_window   // Draw in main window
#property indicator_buffers 1       // Number of buffers
#property indicator_plots   1       // Number of plots
#property indicator_type1   DRAW_LINE  // Drawing type
#property indicator_color1  clrBlue    // Color

//--- Indicator buffer
double MyIndicatorBuffer[];

int OnInit()
  {
   //--- Set indicator buffer
   SetIndexBuffer(0, MyIndicatorBuffer, INDICATOR_DATA);
   //--- Set plotting parameters
   PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_LINE);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, clrBlue);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, 0.0);
   return(INIT_SUCCEEDED);
  }

int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
  {
   //--- Check for minimum bars
   if(rates_total < 2) return(0);

   //--- Start position
   int start;
   if(prev_calculated == 0)
     {
      //--- First calculation
      start = 0;
      //--- Set empty values
      ArrayInitialize(MyIndicatorBuffer, 0.0);
     }
   else
     {
      //--- Recalculate last bar
      start = prev_calculated - 1;
     }

   //--- Main calculation loop
   for(int i = start; i < rates_total; i++)
     {
      //--- Simple moving average calculation
      MyIndicatorBuffer[i] = (close[i] + close[i-1]) / 2.0;
     }

   //--- Return value
   return(rates_total);
  }
```

## Indicator Properties

### Display Settings

```mql5
#property indicator_chart_window     // Indicator in main chart window
#property indicator_separate_window  // Indicator in separate window
#property indicator_buffers 2        // Number of indicator buffers
#property indicator_plots   2        // Number of plots
#property indicator_minimum 0        // Minimum vertical scale value
#property indicator_maximum 100      // Maximum vertical scale value
#property indicator_level1 20        // Horizontal level 1
#property indicator_level2 80        // Horizontal level 2
```

### Plot Styles

```mql5
#property indicator_type1   DRAW_LINE       // Line
#property indicator_type2   DRAW_HISTOGRAM  // Histogram
#property indicator_type3   DRAW_ARROW      // Arrow
#property indicator_type4   DRAW_ZIGZAG     // Zigzag
#property indicator_type5   DRAW_FILLING    // Filling
#property indicator_type6   DRAW_BARS       // Bars
#property indicator_type7   DRAW_CANDLES    // Candlesticks
```

### Colors

```mql5
#property indicator_color1  clrBlue
#property indicator_color2  clrRed,clrGreen  // Multiple colors
```

### Line Width

```mql5
#property indicator_width1  2  // Line width
```

### Style

```mql5
#property indicator_style1 STYLE_SOLID    // Solid line
#property indicator_style1 STYLE_DASH     // Dashed line
#property indicator_style1 STYLE_DOT      // Dotted line
#property indicator_style1 STYLE_DASHDOT  // Dash-dot line
```

## Indicator Buffers

### SetIndexBuffer

Binds the indicator buffer array with the specified buffer index.

```mql5
bool SetIndexBuffer(
   int index,           // Buffer index
   double buffer_array[],// Array
   ENUM_INDEXBUFFER_TYPE data_type=INDICATOR_DATA  // Data type
   );
```

**Data Types:**
- `INDICATOR_DATA` - Data buffer for drawing
- `INDICATOR_COLOR_INDEX` - Color index buffer
- `INDICATOR_CALCULATIONS` - Calculation buffer (not displayed)

### PlotIndexSetInteger

Sets the integer value of the specified plot property.

```mql5
bool PlotIndexSetInteger(
   int plot_index,      // Plot index
   int prop_id,         // Property identifier
   int prop_value       // Value
   );
```

**Properties:**
- `PLOT_DRAW_TYPE` - Drawing style
- `PLOT_LINE_COLOR` - Line color
- `PLOT_LINE_STYLE` - Line style
- `PLOT_LINE_WIDTH` - Line width
- `PLOT_ARROW_SHIFT` - Vertical shift of arrows
- `PLOT_SHOW_DATA` - Show values in Data Window
- `PLOT_DRAW_BEGIN` - Bar index to start drawing from

### PlotIndexSetDouble

Sets the double value of the specified plot property.

```mql5
bool PlotIndexSetDouble(
   int plot_index,      // Plot index
   int prop_id,         // Property identifier
   double prop_value    // Value
   );
```

**Properties:**
- `PLOT_EMPTY_VALUE` - Empty value for plotting

### PlotIndexSetString

Sets the string value of the specified plot property.

```mql5
bool PlotIndexSetString(
   int plot_index,      // Plot index
   int prop_id,         // Property identifier
   string prop_value    // Value
   );
```

**Properties:**
- `PLOT_LABEL` - Name for DataWindow and tooltips

## Indicator Handles

### iCustom

Creates a handle of a custom indicator.

```mql5
int iCustom(
   string symbol,               // Symbol name
   ENUM_TIMEFRAMES period,      // Chart period
   string name                  // Custom indicator name
   ...                          // Indicator input parameters
   );
```

**Parameters:**
- `symbol`: Symbol name (NULL for current symbol)
- `period`: Chart period (0 for current period)
- `name`: Custom indicator name
- `...`: Input parameters of the custom indicator

**Return Value:**
Handle of the created indicator. Returns INVALID_HANDLE on failure.

**Example:**
```mql5
//--- Create custom indicator handle
int handle = iCustom(_Symbol, PERIOD_CURRENT, "MyIndicator",
                     14,          // First input parameter
                     true,        // Second input parameter
                     clrBlue);    // Third input parameter

if(handle == INVALID_HANDLE)
  {
   Print("Failed to create custom indicator handle");
   return;
  }

//--- Release indicator handle when done
IndicatorRelease(handle);
```

### IndicatorRelease

Deletes indicator handle and frees memory.

```mql5
bool IndicatorRelease(
   int indicator_handle  // Indicator handle
   );
```

### IndicatorBuffers

Allocates memory for indicator buffers.

```mql5
int IndicatorBuffers(
   int count  // Number of buffers
   );
```

### CopyBufferValue

Copies data from an indicator buffer to an array.

```mql5
bool CopyBuffer(
   int indicator_handle,  // Indicator handle
   int buffer_num,        // Buffer index
   int start_pos,         // Start position
   int count,             // Amount to copy
   double buffer[]        // Target array
   );
```

## Drawing Styles

### DRAW_LINE

Draws a line connecting points.

```mql5
PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_LINE);
```

### DRAW_HISTOGRAM

Draws a histogram (vertical bars).

```mql5
PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_HISTOGRAM);
```

### DRAW_ARROW

Draws arrows (symbols) at specified points.

```mql5
PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_ARROW);
PlotIndexSetInteger(0, PLOT_ARROW, 233);  // Arrow code
```

### DRAW_ZIGZAG

Draws segments between non-empty values.

```mql5
PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_ZIGZAG);
```

### DRAW_FILLING

Fills area between two indicator buffers.

```mql5
PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_FILLING);
```

### DRAW_BARS

Draws bars similar to OHLC chart.

```mql5
PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_BARS);
```

### DRAW_CANDLES

Draws candlesticks.

```mql5
PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_CANDLES);
```

## Multi-Symbol Indicators

Indicators can calculate values for other symbols:

```mql5
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
  {
   //--- Get data for another symbol
   double other_close[];
   ArraySetAsSeries(other_close, true);
   int copied = CopyClose("EURUSD", PERIOD_CURRENT, 0, rates_total, other_close);
   if(copied <= 0) return(0);

   //--- Calculate using data from another symbol
   for(int i = 0; i < copied; i++)
     {
      //--- Calculation using other symbol data
     }

   return(rates_total);
  }
```

## Best Practices

1. **Always check array sizes** before accessing elements
2. **Use prev_calculated** efficiently to avoid recalculating all bars
3. **Set empty values** for bars without data
4. **Release handles** when done using IndicatorRelease()
5. **Validate input parameters** in OnInit()
6. **Use appropriate drawing styles** for your indicator type
7. **Consider performance** - avoid complex calculations in OnCalculate()
8. **Use SetIndexBuffer** correctly for each buffer
