# Chart Operations

Functions for setting chart properties (ChartSetInteger, ChartSetDouble, ChartSetString) are asynchronous and are used for sending update commands to a chart. If these functions are executed successfully, the command is included in the common queue of the chart events. Chart property changes are implemented along with handling of the events queue of this chart.

Thus, do not expect an immediate update of the chart after calling asynchronous functions. Use the ChartRedraw() function to forcedly update the chart appearance and properties.

## Table of Contents

- [Quick Start](#quick-start)
- [Functions List](#functions-list)
- [Chart ID Operations](#chart-id-operations)
- [Chart Properties](#chart-properties)
- [Working with Chart Windows](#working-with-chart-windows)
- [Screen Coordinates](#screen-coordinates)
- [Multi-Chart Management](#multi-chart-management)
- [Chart Automation Examples](#chart-automation-examples)
- [Performance Considerations](#performance-considerations)
- [Event Handling](#event-handling)
- [See Also](#see-also)

---

## Quick Start

### Essential Chart Operations

```mql5
// Get current chart ID
long chartID = ChartID();

// Open new chart
long newChart = ChartOpen("EURUSD", PERIOD_H1);

// Change chart symbol/period
ChartSetSymbolPeriod(0, "GBPUSD", PERIOD_M15);

// Force redraw
ChartRedraw(0);

// Close chart
ChartClose(newChart);
```

---

## Functions List

| Function | Action |
| --- | --- |
| ChartApplyTemplate | Applies a specific template from a specified file to the chart |
| ChartSaveTemplate | Saves current chart settings in a template with a specified name |
| ChartWindowFind | Returns the number of a subwindow where an indicator is drawn |
| ChartTimePriceToXY | Converts the coordinates of a chart from the time/price representation to the X and Y coordinates |
| ChartXYToTimePrice | Converts the X and Y coordinates on a chart to the time and price values |
| ChartOpen | Opens a new chart with the specified symbol and period |
| ChartClose | Closes the specified chart |
| ChartFirst | Returns the ID of the first chart of the client terminal |
| ChartNext | Returns the chart ID of the chart next to the specified one |
| ChartSymbol | Returns the symbol name of the specified chart |
| ChartPeriod | Returns the period value of the specified chart |
| ChartRedraw | Calls a forced redrawing of a specified chart |
| ChartSetDouble | Sets the double value for a corresponding property of the specified chart |
| ChartSetInteger | Sets the integer value (datetime, int, color, bool or char) for a corresponding property of the specified chart |
| ChartSetString | Sets the string value for a corresponding property of the specified chart |
| ChartGetDouble | Returns the double value property of the specified chart |
| ChartGetInteger | Returns the integer value property of the specified chart |
| ChartGetString | Returns the string value property of the specified chart |
| ChartNavigate | Performs shift of the specified chart by the specified number of bars relative to the specified position in the chart |
| ChartID | Returns the ID of the current chart |
| ChartIndicatorAdd | Adds an indicator with the specified handle into a specified chart window |
| ChartIndicatorDelete | Removes an indicator with a specified name from the specified chart window |
| ChartIndicatorGet | Returns the handle of the indicator with the specified short name in the specified chart window |
| ChartIndicatorName | Returns the short name of the indicator by the number in the indicators list on the specified chart window |
| ChartIndicatorsTotal | Returns the number of all indicators applied to the specified chart window. |
| ChartWindowOnDropped | Returns the number (index) of the chart subwindow the Expert Advisor or script has been dropped to |
| ChartPriceOnDropped | Returns the price coordinate of the chart point the Expert Advisor or script has been dropped to |
| ChartTimeOnDropped | Returns the time coordinate of the chart point the Expert Advisor or script has been dropped to |
| ChartXOnDropped | Returns the X coordinate of the chart point the Expert Advisor or script has been dropped to |
| ChartYOnDropped | Returns the Y coordinate of the chart point the Expert Advisor or script has been dropped to |
| ChartSetSymbolPeriod | Changes the symbol value and a period of the specified chart |
| ChartScreenShot | Provides a screenshot of the chart of its current state in a GIF, PNG or BMP format depending on specified extension |

## ChartOpen

Opens a new chart with the specified symbol and period.

```mql5
long ChartOpen(
   string symbol,      // Symbol name
   ENUM_TIMEFRAMES period  // Chart period
   );
```

**Parameters:**
- `symbol`: Symbol name
- `period`: Chart period (ENUM_TIMEFRAMES)

**Return Value:**
Chart ID. If the chart has not been opened, returns 0.

## ChartClose

Closes the specified chart.

```mql5
bool ChartClose(
   long chart_id=0  // Chart ID (0 - current chart)
   );
```

**Return Value:**
Returns true if successful, otherwise false.

## ChartID

Returns the ID of the current chart.

```mql5
long ChartID();
```

**Return Value:**
Chart ID.

## ChartRedraw

Forces a chart redraw.

```mql5
void ChartRedraw(
   long chart_id=0  // Chart ID (0 - current chart)
   );
```

**Note:**
This function is useful after applying changes to the chart to see them immediately.

## ChartSetSymbolPeriod

Changes the symbol and period for the specified chart.

```mql5
bool ChartSetSymbolPeriod(
   long chart_id,        // Chart ID
   string symbol,        // Symbol
   ENUM_TIMEFRAMES period  // Chart period
   );
```

## ChartIndicatorAdd

Adds an indicator with the specified handle to the specified chart window.

```mql5
bool ChartIndicatorAdd(
   long chart_id,              // Chart ID
   int sub_window,             // Number of the chart subwindow
   int indicator_handle        // Indicator handle
   );
```

**Parameters:**
- `chart_id`: Chart ID (0 - current chart)
- `sub_window`: Number of the chart subwindow (0 - main window)
- `indicator_handle`: Indicator handle

**Return Value:**
Returns true if successful, otherwise false.

## ChartIndicatorDelete

Deletes an indicator with the specified name from the specified chart subwindow.

```mql5
bool ChartIndicatorDelete(
   long chart_id,        // Chart ID
   int sub_window,       // Number of the chart subwindow
   string indicator_shortname  // Short name of the indicator
   );
```

## ChartApplyTemplate

Applies the specified template to the chart.

```mql5
bool ChartApplyTemplate(
   long chart_id,        // Chart ID
   string template_name  // Name of the template file
   );
```

## ChartSaveTemplate

Saves the current chart settings to the specified template.

```mql5
bool ChartSaveTemplate(
   long chart_id,        // Chart ID
   string template_name  // Name of the template file
   );
```

## ChartTimePriceToXY

Converts time and price coordinates to X and Y coordinates.

```mql5
bool ChartTimePriceToXY(
   long chart_id,        // Chart ID
   datetime time,        // Time
   double price,         // Price
   int& x,               // X coordinate (reference)
   int& y                // Y coordinate (reference)
   );
```

**Return Value:**
Returns true if successful, otherwise false.

## ChartXYToTimePrice

Converts X and Y coordinates to time and price coordinates.

```mql5
bool ChartXYToTimePrice(
   long chart_id,        // Chart ID
   int x,                // X coordinate
   int y,                // Y coordinate
   int& sub_window,      // Number of the chart subwindow (reference)
   datetime& time,       // Time (reference)
   double& price         // Price (reference)
   );
```

**Return Value:**
Returns true if successful, otherwise false.

## ChartScreenShot

Creates a screenshot of the current chart.

```mql5
bool ChartScreenShot(
   long chart_id,        // Chart ID
   string filename,      // File name
   int width,            // Width in pixels
   int height,           // Height in pixels
   ENUM_ALIGN_MODE align_mode=ALIGN_RIGHT  // Alignment type
   );
```

**Parameters:**
- `chart_id`: Chart ID (0 - current chart)
- `filename`: Name of the file to save
- `width`: Width in pixels
- `height`: Height in pixels
- `align_mode`: Chart alignment type

**Return Value:**
Returns true if successful, otherwise false.
