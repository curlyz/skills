---
title: Optimization Frames
source: https://www.mql5.com/en/docs/optimization_frames
category: Advanced
priority: IMPORTANT
tags: [strategy-tester, optimization, frames, on-tester, custom-criteria]
---

# Optimization Frames

## Table of Contents

- [Overview](#overview)
- [Frame Functions](#frame-functions)
  - [FrameAdd](#frameadd)
  - [FrameNext](#framenext)
  - [FrameInputs](#frameinputs)
  - [FrameOutputs](#frameoutputs)
  - [FrameFirst](#framefirst)
  - [FrameFilter](#framefilter)
  - [ParameterGetRange](#parametergetrange)
  - [ParameterSetRange](#parametersetrange)
- [Event Handlers](#event-handlers)
  - [OnTester](#ontester)
  - [OnTesterPass](#ontesterpass)
  - [OnTesterInit](#ontesterinit)
  - [OnTesterDeinit](#ontesterdeinit)
- [Practical Examples](#practical-examples)
  - [Custom Optimization Criterion](#custom-optimization-criterion)
  - [Processing Optimization Results](#processing-optimization-results)
  - [Finding Optimal Parameters](#finding-optimal-parameters)
  - [Exporting Results to CSV](#exporting-results-to-csv)
- [Best Practices](#best-practices)
- [Performance Considerations](#performance-considerations)
- [MQL5 Cloud Network Limits](#mql5-cloud-network-limits)
- [See Also](#see-also)

---

## Overview

**Optimization Frames** provide a powerful mechanism for working with Strategy Tester optimization results in MQL5. When you run an Expert Advisor in the Strategy Tester, you can create custom data arrays and save them using frames during the optimization process.

### Key Concepts

**What are Frames?**
- Special data structures that store optimization pass results
- Can contain simple types or simple structures (no strings, class objects, or dynamic arrays)
- Saved to `*.MQD` files in `terminal_directory\MQL5\Files\Tester` folder
- No limit on the number of frames

**When to Use Frames:**
- Custom optimization criteria beyond built-in statistics
- Collecting detailed data during optimization passes
- Real-time analysis of optimization results
- Post-processing optimization data
- Exporting optimization results for external analysis

**Frame Workflow:**
```
Optimization Pass → OnTester() → FrameAdd() → Frame Received → OnTesterPass() → FrameNext()/FrameInputs()
```

---

## Frame Functions

### FrameAdd

Adds a frame with data to optimization results.

**Syntax:**
```mql5
bool FrameAdd(
   const string  name,       // Public name/label
   long          id,         // Public ID
   double        value,      // Value (used for sorting)
   const string  filename    // Name of data file (optional)
   );

bool FrameAdd(
   const string  name,       // Public name/label
   long          id,         // Public ID
   double        value,      // Value (used for sorting)
   const void&   data[]      // Array of any type
   );
```

**Parameters:**
- `name` - Public name/label for the frame
- `id` - Public ID for grouping or filtering frames
- `value` - Numeric value used for sorting in optimization results
- `filename` - Name of file containing data (optional)
- `data[]` - Array of any type containing frame data

**Return Value:**
Returns `true` on success, `false` on failure. Check `GetLastError()` for error information.

**Example:**
```mql5
double OnTester()
{
   // Calculate custom statistics
   double profit = TesterStatistics(STAT_PROFIT);
   double trades = TesterStatistics(STAT_TRADES);
   double customMetric = profit / MathMax(trades, 1);

   // Prepare data array
   double results[3];
   results[0] = profit;
   results[1] = trades;
   results[2] = customMetric;

   // Add frame
   if(!FrameAdd("CustomMetrics", 0, customMetric, results))
   {
      Print("FrameAdd error: ", GetLastError());
   }

   return customMetric;
}
```

---

### FrameNext

Reads a frame and moves the pointer to the next one.

**Syntax:**
```mql5
bool FrameNext(
   double&      value,      // Receives frame value
   long&        id,         // Receives frame ID
   string&      name        // Receives frame name
   );

bool FrameNext(
   double&      value,
   long&        id,
   string&      name,
   double&      data[]      // Receives frame data array
   );

bool FrameNext(
   double&      value,
   long&        id,
   string&      name,
   long&        pass        // Receives pass number
   );
```

**Parameters:**
- `value` - Reference to variable receiving frame value
- `id` - Reference to variable receiving frame ID
- `name` - Reference to variable receiving frame name
- `data[]` - Array to receive frame data (optional)
- `pass` - Reference to variable receiving pass number (optional)

**Return Value:**
Returns `true` if next frame exists and was read, `false` if no more frames.

**Example:**
```mql5
void ProcessFrames()
{
   double value;
   long id;
   string name;

   // Move to first frame
   FrameFirst();

   // Iterate through all frames
   while(FrameNext(value, id, name))
   {
      PrintFormat("Frame: %s, ID: %d, Value: %.2f", name, id, value);
   }
}
```

---

### FrameInputs

Receives input parameters for the current frame (optimization pass).

**Syntax:**
```mql5
bool FrameInputs(
   double&      parameters[]   // Array to receive input parameters
   );

bool FrameInputs(
   long&        pass           // Receives pass number
   );
```

**Parameters:**
- `parameters[]` - Array to receive input parameter values
- `pass` - Reference to variable receiving pass number (optional)

**Return Value:**
Returns `true` on success, `false` on failure.

**Note:**
The `parameters[]` array must be large enough to hold all input parameters. Use `MQL5InfoInteger(MQL5_INPUT_PARAMETERS)` to get the count.

**Example:**
```mql5
void AnalyzePassParameters()
{
   double params[];
   int paramCount = (int)MQL5InfoInteger(MQL5_INPUT_PARAMETERS);

   ArrayResize(params, paramCount);

   if(FrameInputs(params))
   {
      Print("Input parameters for this pass:");
      for(int i = 0; i < paramCount; i++)
      {
         PrintFormat("Parameter[%d] = %.2f", i, params[i]);
      }
   }
}
```

---

### FrameOutputs

Receives output values (data) from the current frame.

**Syntax:**
```mql5
bool FrameOutputs(
   double&      data[]        // Array to receive output data
   );
```

**Parameters:**
- `data[]` - Array to receive frame output data

**Return Value:**
Returns `true` on success, `false` on failure.

**Example:**
```mql5
void ReadFrameData()
{
   double value;
   long id;
   string name;
   double data[];

   if(FrameNext(value, id, name))
   {
      // Get the actual data stored in frame
      if(FrameOutputs(data))
      {
         PrintFormat("Frame '%s' contains %d data points", name, ArraySize(data));
         for(int i = 0; i < ArraySize(data); i++)
         {
            PrintFormat("Data[%d] = %.2f", i, data[i]);
         }
      }
   }
}
```

---

### FrameFirst

Moves the frame reading pointer to the beginning and resets any previously set filter.

**Syntax:**
```mql5
bool FrameFirst();
```

**Return Value:**
Returns `true` on success, `false` on failure.

**Example:**
```mql5
void ProcessAllFrames()
{
   // Reset to beginning
   FrameFirst();

   double value;
   long id;
   string name;

   while(FrameNext(value, id, name))
   {
      // Process frame
      PrintFormat("Processing frame: %s", name);
   }
}
```

---

### FrameFilter

Sets a frame reading filter and moves the pointer to the beginning.

**Syntax:**
```mql5
bool FrameFilter(
   const string  name,        // Filter by frame name ("" = all names)
   long          id           // Filter by frame ID (-1 = all IDs)
   );
```

**Parameters:**
- `name` - Frame name filter (empty string `""` = all names)
- `id` - Frame ID filter (`-1` = all IDs)

**Return Value:**
Returns `true` on success, `false` on failure.

**Behavior:**
- If `name` is empty string, filters only by `id`
- If `id` is `-1`, filters only by `name`
- If both specified, filters by both criteria
- Automatically moves pointer to beginning after setting filter

**Example:**
```mql5
void FilterSpecificFrames()
{
   // Filter only frames named "CustomMetrics" with ID 0
   FrameFilter("CustomMetrics", 0);

   double value;
   long id;
   string name;

   while(FrameNext(value, id, name))
   {
      PrintFormat("Filtered frame: %s (ID: %d, Value: %.2f)", name, id, value);
   }
}

void FilterAllFramesByID(long frameID)
{
   // Filter all frames with specific ID
   FrameFilter("", frameID);

   double value;
   long id;
   string name;

   while(FrameNext(value, id, name))
   {
      PrintFormat("Frame ID %d: %s = %.2f", id, name, value);
   }
}
```

---

### ParameterGetRange

Receives data on the values range and change step for an input variable during optimization.

**Syntax:**
```mql5
bool ParameterGetRange(
   const string  param_name,  // Parameter name
   bool&         enable,      // Enabled for optimization
   long&         value,       // Current value
   long&         start,       // Start value
   long&         step,        // Step value
   long&         stop         // Stop value
   );

bool ParameterGetRange(
   const string  param_name,
   bool&         enable,
   double&       value,
   double&       start,
   double&       step,
   double&       stop
   );
```

**Parameters:**
- `param_name` - Name of input parameter
- `enable` - Receives whether parameter is enabled for optimization
- `value` - Receives current parameter value
- `start` - Receives start value of optimization range
- `step` - Receives step value for optimization
- `stop` - Receives stop value of optimization range

**Return Value:**
Returns `true` on success, `false` on failure.

**Example:**
```mql5
void OnTesterInit()
{
   // Get range for long parameter
   string paramName = "TakeProfit";
   bool enabled;
   long currentValue, startVal, stepVal, stopVal;

   if(ParameterGetRange(paramName, enabled, currentValue, startVal, stepVal, stopVal))
   {
      PrintFormat("Parameter: %s", paramName);
      PrintFormat("  Enabled: %s", enabled ? "Yes" : "No");
      PrintFormat("  Range: %d to %d (step: %d)", startVal, stopVal, stepVal);
      PrintFormat("  Current: %d", currentValue);
   }

   // Get range for double parameter
   string dblParam = "LotSize";
   double lotValue, lotStart, lotStep, lotStop;

   if(ParameterGetRange(dblParam, enabled, lotValue, lotStart, lotStep, lotStop))
   {
      PrintFormat("Double Parameter: %s", dblParam);
      PrintFormat("  Range: %.2f to %.2f (step: %.2f)", lotStart, lotStop, lotStep);
   }
}
```

---

### ParameterSetRange

Specifies whether to use an input variable during optimization and sets its range.

**Syntax:**
```mql5
bool ParameterSetRange(
   const string  param_name,  // Parameter name
   bool          enable,      // Enable for optimization
   long          value,       // Current value
   long          start,       // Start value
   long          step,        // Step value
   long          stop         // Stop value
   );

bool ParameterSetRange(
   const string  param_name,
   bool          enable,
   double        value,
   double        start,
   double        step,
   double        stop
   );
```

**Parameters:**
- `param_name` - Name of input parameter to configure
- `enable` - `true` to enable for optimization, `false` to use fixed value
- `value` - Current/fixed value
- `start` - Start value for optimization range
- `step` - Step value for optimization
- `stop` - Stop value for optimization range

**Return Value:**
Returns `true` on success, `false` on failure.

**Example:**
```mql5
void OnTesterInit()
{
   // Disable a parameter from optimization (use fixed value)
   ParameterSetRange("MagicNumber", false, 123456, 0, 0, 0);

   // Enable long parameter with range
   ParameterSetRange("TakeProfit", true, 50, 30, 10, 100);

   // Enable double parameter with range
   ParameterSetRange("LotSize", true, 0.1, 0.1, 0.1, 1.0);

   // Enable bool parameter
   ParameterSetRange("UseTrailing", true, 0, 0, 1, 1);

   Print("Optimization parameters configured");
}
```

---

## Event Handlers

### OnTester

Called after history testing of an Expert Advisor is complete. Returns a double value used as custom optimization criterion.

**Syntax:**
```mql5
double OnTester();
```

**Return Value:**
Double value used as custom optimization criterion. This value determines ranking in genetic optimization.

**When Called:**
- After each optimization pass completes
- After single test completion
- NOT called during visual mode (use OnDeinit instead)

**Best Practices:**
- Calculate custom performance metrics
- Use FrameAdd() to save detailed data
- Return meaningful optimization criterion value
- Handle division by zero for ratio calculations

**Example:**
```mql5
input double MinProfitFactor = 2.0;
input int    MinTrades = 10;

double OnTester()
{
   // Get statistics
   double profit = TesterStatistics(STAT_PROFIT);
   double dd = TesterStatistics(STAT_EQUITY_DDREL_PERCENT);
   double trades = TesterStatistics(STAT_TRADES);
   double profitFactor = TesterStatistics(STAT_PROFIT_FACTOR);
   double recovery = TesterStatistics(STAT_RECOVERY_FACTOR);

   // Validate minimum requirements
   if(trades < MinTrades || profitFactor < MinProfitFactor)
      return 0;  // Reject this pass

   // Calculate custom criterion (weighted combination)
   double customScore = (profit * 0.4) +
                        (recovery * 10.0) +
                        (profitFactor * 20.0) -
                        (dd * 2.0);

   // Save detailed metrics to frame
   double metrics[5];
   metrics[0] = profit;
   metrics[1] = dd;
   metrics[2] = trades;
   metrics[3] = profitFactor;
   metrics[4] = recovery;

   FrameAdd("Metrics", 0, customScore, metrics);

   return customScore;
}
```

---

### OnTesterPass

Handler for the TesterPass event, generated when a frame is received during optimization.

**Syntax:**
```mql5
void OnTesterPass();
```

**When Called:**
- Automatically when FrameAdd() is called during optimization
- For each frame received from testing agents
- Allows real-time processing of optimization results

**Key Features:**
- Expert Advisor automatically loaded on separate chart during optimization
- Can use FrameNext() to read received frames
- Provides dynamic analysis without waiting for optimization completion
- Perfect for progress monitoring and intermediate results

**Example:**
```mql5
// Global variables for tracking
int totalPasses = 0;
double bestScore = 0;
int bestPass = 0;

void OnTesterPass()
{
   double value;
   long id;
   string name;

   // Read new frames
   while(FrameNext(value, id, name))
   {
      totalPasses++;

      // Track best result
      if(value > bestScore)
      {
         bestScore = value;
         long pass;
         FrameInputs(pass);
         bestPass = (int)pass;

         PrintFormat("New best: Pass %d, Score: %.2f", bestPass, bestScore);
      }

      // Update progress every 100 passes
      if(totalPasses % 100 == 0)
      {
         PrintFormat("Processed %d passes, Best: %.2f (Pass %d)",
                     totalPasses, bestScore, bestPass);
      }
   }
}
```

---

### OnTesterInit

Called before optimization starts. Used to configure optimization parameters.

**Syntax:**
```mql5
void OnTesterInit();
```

**When Called:**
- Once before optimization begins
- Before any optimization passes run
- Perfect for setting up parameter ranges

**Common Uses:**
- Configure parameter ranges with ParameterSetRange()
- Display optimization settings
- Initialize tracking variables
- Validate optimization configuration

**Example:**
```mql5
datetime optStartTime;

void OnTesterInit()
{
   optStartTime = TimeLocal();

   // Configure optimization parameters programmatically
   ParameterSetRange("FastMA", true, 12, 5, 1, 20);
   ParameterSetRange("SlowMA", true, 26, 20, 1, 50);
   ParameterSetRange("SignalMA", true, 9, 5, 1, 15);
   ParameterSetRange("LotSize", true, 0.1, 0.1, 0.1, 0.5);

   // Get and display configuration
   Print("=== Optimization Configuration ===");

   string paramName = "FastMA";
   bool enabled;
   long val, start, step, stop;

   if(ParameterGetRange(paramName, enabled, val, start, step, stop))
   {
      PrintFormat("%s: %s, Range: %d-%d (step: %d)",
                  paramName,
                  enabled ? "Enabled" : "Disabled",
                  start, stop, step);
   }

   PrintFormat("Optimization started at: %s",
               TimeToString(optStartTime, TIME_DATE|TIME_MINUTES));
}
```

---

### OnTesterDeinit

Called after optimization completes.

**Syntax:**
```mql5
void OnTesterDeinit();
```

**When Called:**
- After optimization finishes (all passes complete)
- Before Expert Advisor is removed from chart
- Perfect for final analysis and cleanup

**Common Uses:**
- Process all collected frames
- Generate final reports
- Export optimization results
- Clean up resources

**Example:**
```mql5
void OnTesterDeinit()
{
   datetime optEndTime = TimeLocal();
   long duration = optEndTime - optStartTime;

   PrintFormat("=== Optimization Complete ===");
   PrintFormat("Duration: %s", TimeToString(duration, TIME_MINUTES|TIME_SECONDS));

   // Process all frames
   FrameFirst();

   int passCount = 0;
   double totalValue = 0;
   double maxValue = -DBL_MAX;
   double minValue = DBL_MAX;

   double value;
   long id;
   string name;

   while(FrameNext(value, id, name))
   {
      passCount++;
      totalValue += value;
      maxValue = MathMax(maxValue, value);
      minValue = MathMin(minValue, value);
   }

   if(passCount > 0)
   {
      double avgValue = totalValue / passCount;

      PrintFormat("Total passes: %d", passCount);
      PrintFormat("Average score: %.2f", avgValue);
      PrintFormat("Best score: %.2f", maxValue);
      PrintFormat("Worst score: %.2f", minValue);

      // Find and display best parameters
      FindBestParameters();
   }

   Print("=== End of Report ===");
}

void FindBestParameters()
{
   FrameFirst();

   double bestValue = -DBL_MAX;
   long bestPass = -1;

   double value;
   long id;
   string name;
   long pass;

   // Find best pass
   while(FrameNext(value, id, name, pass))
   {
      if(value > bestValue)
      {
         bestValue = value;
         bestPass = pass;
      }
   }

   // Get parameters for best pass
   if(bestPass >= 0)
   {
      double params[];
      int paramCount = (int)MQL5InfoInteger(MQL5_INPUT_PARAMETERS);
      ArrayResize(params, paramCount);

      if(FrameInputs(params))
      {
         Print("\n=== Best Parameters ===");
         for(int i = 0; i < paramCount; i++)
         {
            PrintFormat("Parameter[%d] = %.2f", i, params[i]);
         }
         PrintFormat("Score: %.2f", bestValue);
      }
   }
}
```

---

## Practical Examples

### Custom Optimization Criterion

Calculate custom optimization metric combining multiple statistics.

```mql5
input double MinProfitFactor = 1.5;
input double MaxDrawdown = 30.0;
input int    MinTrades = 20;

// Custom weights
input double WeightProfit = 0.3;
input double WeightProfitFactor = 0.3;
input double WeightRecovery = 0.2;
input double WeightSharpe = 0.2;

double OnTester()
{
   // Get all relevant statistics
   double profit = TesterStatistics(STAT_PROFIT);
   double profitFactor = TesterStatistics(STAT_PROFIT_FACTOR);
   double recoveryFactor = TesterStatistics(STAT_RECOVERY_FACTOR);
   double sharpeRatio = TesterStatistics(STAT_SHARPE_RATIO);
   double trades = TesterStatistics(STAT_TRADES);
   double dd = TesterStatistics(STAT_EQUITY_DDREL_PERCENT);

   // Apply filters - reject if doesn't meet minimum criteria
   if(trades < MinTrades)
   {
      return 0;  // Not enough trades
   }

   if(profitFactor < MinProfitFactor)
   {
      return 0;  // Profit factor too low
   }

   if(dd > MaxDrawdown)
   {
      return 0;  // Drawdown too high
   }

   // Normalize metrics to 0-100 scale
   double normProfit = NormalizeValue(profit, 0, 10000);
   double normPF = NormalizeValue(profitFactor, 1.0, 5.0);
   double normRecovery = NormalizeValue(recoveryFactor, 0, 10);
   double normSharpe = NormalizeValue(sharpeRatio, 0, 5);

   // Calculate weighted score
   double customScore = (normProfit * WeightProfit) +
                        (normPF * WeightProfitFactor) +
                        (normRecovery * WeightRecovery) +
                        (normSharpe * WeightSharpe);

   // Save all metrics for post-analysis
   double metrics[8];
   metrics[0] = customScore;      // Overall score
   metrics[1] = profit;           // Total profit
   metrics[2] = profitFactor;     // Profit factor
   metrics[3] = recoveryFactor;   // Recovery factor
   metrics[4] = sharpeRatio;      // Sharpe ratio
   metrics[5] = trades;           // Number of trades
   metrics[6] = dd;               // Drawdown %
   metrics[7] = TesterStatistics(STAT_EXPECTED_PAYOFF);  // Expected payoff

   FrameAdd("CustomOptimization", 0, customScore, metrics);

   return customScore;
}

double NormalizeValue(double value, double min, double max)
{
   if(max == min) return 50.0;
   double normalized = ((value - min) / (max - min)) * 100.0;
   return MathMax(0, MathMin(100, normalized));
}
```

---

### Processing Optimization Results

Complete example of processing all frames after optimization.

```mql5
// Global variables
int g_totalFrames = 0;
double g_bestScore = -DBL_MAX;
double g_worstScore = DBL_MAX;
double g_sumScore = 0;

void OnTesterPass()
{
   double value;
   long id;
   string name;

   // Process all new frames
   while(FrameNext(value, id, name))
   {
      g_totalFrames++;

      // Track statistics
      g_sumScore += value;
      g_bestScore = MathMax(g_bestScore, value);
      g_worstScore = MathMin(g_worstScore, value);

      // Print progress every 50 frames
      if(g_totalFrames % 50 == 0)
      {
         double avgScore = g_sumScore / g_totalFrames;
         PrintFormat("Progress: %d frames | Avg: %.2f | Best: %.2f | Worst: %.2f",
                     g_totalFrames, avgScore, g_bestScore, g_worstScore);
      }
   }
}

void OnTesterDeinit()
{
   Print("\n=== Final Optimization Report ===");

   // Analyze results by score ranges
   AnalyzeScoreDistribution();

   // Find top 10 results
   FindTopResults(10);

   // Analyze parameter correlations
   AnalyzeParameterCorrelations();
}

void AnalyzeScoreDistribution()
{
   Print("\n--- Score Distribution ---");

   int ranges[5] = {0};  // 0-20, 20-40, 40-60, 60-80, 80-100

   FrameFirst();

   double value;
   long id;
   string name;

   while(FrameNext(value, id, name))
   {
      int rangeIndex = (int)(value / 20.0);
      if(rangeIndex >= 5) rangeIndex = 4;
      ranges[rangeIndex]++;
   }

   PrintFormat("Excellent (80-100): %d", ranges[4]);
   PrintFormat("Good (60-80):      %d", ranges[3]);
   PrintFormat("Average (40-60):   %d", ranges[2]);
   PrintFormat("Poor (20-40):      %d", ranges[1]);
   PrintFormat("Very Poor (0-20):  %d", ranges[0]);
}

void FindTopResults(int topN)
{
   PrintFormat("\n--- Top %d Results ---", topN);

   // Collect all results
   struct ResultInfo
   {
      double score;
      long pass;
      double params[];
   };

   ResultInfo results[];
   FrameFirst();

   double value;
   long id;
   string name;
   long pass;

   while(FrameNext(value, id, name, pass))
   {
      int size = ArraySize(results);
      ArrayResize(results, size + 1);

      results[size].score = value;
      results[size].pass = pass;

      int paramCount = (int)MQL5InfoInteger(MQL5_INPUT_PARAMETERS);
      ArrayResize(results[size].params, paramCount);
      FrameInputs(results[size].params);
   }

   // Sort by score (descending)
   for(int i = 0; i < ArraySize(results) - 1; i++)
   {
      for(int j = i + 1; j < ArraySize(results); j++)
      {
         if(results[j].score > results[i].score)
         {
            ResultInfo temp = results[i];
            results[i] = results[j];
            results[j] = temp;
         }
      }
   }

   // Display top N
   int count = MathMin(topN, ArraySize(results));
   for(int i = 0; i < count; i++)
   {
      PrintFormat("#%d Score: %.2f | Pass: %d", i + 1, results[i].score, results[i].pass);

      // Display parameters
      for(int p = 0; p < ArraySize(results[i].params); p++)
      {
         PrintFormat("  Param[%d] = %.2f", p, results[i].params[p]);
      }
   }
}

void AnalyzeParameterCorrelations()
{
   Print("\n--- Parameter Analysis ---");

   // Simple analysis: average parameter values for top 20% vs bottom 20%
   // This helps identify which parameter ranges produce better results

   // Implementation depends on your specific parameters
   // This is a placeholder for correlation analysis
}
```

---

### Finding Optimal Parameters

Example of finding and displaying optimal parameter sets.

```mql5
void OnTesterDeinit()
{
   Print("\n=== Finding Optimal Parameters ===");

   // Filter to only get frames with our custom metrics
   FrameFilter("CustomOptimization", 0);

   double bestValue = -DBL_MAX;
   double bestParams[];
   double bestMetrics[];

   double value;
   long id;
   string name;
   double data[];

   // Find best result
   while(FrameNext(value, id, name))
   {
      if(value > bestValue)
      {
         bestValue = value;

         // Get parameters
         int paramCount = (int)MQL5InfoInteger(MQL5_INPUT_PARAMETERS);
         ArrayResize(bestParams, paramCount);
         FrameInputs(bestParams);

         // Get metrics
         FrameOutputs(data);
         ArrayResize(bestMetrics, ArraySize(data));
         ArrayCopy(bestMetrics, data);
      }
   }

   if(bestValue > -DBL_MAX / 2)
   {
      PrintFormat("\nBest Score: %.2f", bestValue);
      Print("\nOptimal Parameters:");

      // Display parameters with names (you need to know your parameter names)
      for(int i = 0; i < ArraySize(bestParams); i++)
      {
         PrintFormat("  Input[%d] = %.2f", i, bestParams[i]);
      }

      Print("\nPerformance Metrics:");
      PrintFormat("  Profit:           %.2f", bestMetrics[1]);
      PrintFormat("  Profit Factor:    %.2f", bestMetrics[2]);
      PrintFormat("  Recovery Factor:  %.2f", bestMetrics[3]);
      PrintFormat("  Sharpe Ratio:     %.2f", bestMetrics[4]);
      PrintFormat("  Trades:           %.0f", bestMetrics[5]);
      PrintFormat("  Drawdown:         %.2f%%", bestMetrics[6]);
      PrintFormat("  Expected Payoff:  %.2f", bestMetrics[7]);
   }
   else
   {
      Print("No valid optimization results found!");
   }

   // Compare with worst result
   FindWorstParameters();
}

void FindWorstParameters()
{
   FrameFilter("CustomOptimization", 0);

   double worstValue = DBL_MAX;
   double worstParams[];

   double value;
   long id;
   string name;

   while(FrameNext(value, id, name))
   {
      if(value < worstValue)
      {
         worstValue = value;

         int paramCount = (int)MQL5InfoInteger(MQL5_INPUT_PARAMETERS);
         ArrayResize(worstParams, paramCount);
         FrameInputs(worstParams);
      }
   }

   PrintFormat("\nWorst Score: %.2f", worstValue);
   Print("Parameters to Avoid:");

   for(int i = 0; i < ArraySize(worstParams); i++)
   {
      PrintFormat("  Input[%d] = %.2f", i, worstParams[i]);
   }
}
```

---

### Exporting Results to CSV

Export optimization results to CSV file for external analysis.

```mql5
void OnTesterDeinit()
{
   ExportToCSV("optimization_results.csv");
}

void ExportToCSV(string filename)
{
   PrintFormat("\n=== Exporting Results to %s ===", filename);

   int fileHandle = FileOpen(filename, FILE_CSV|FILE_WRITE|FILE_ANSI, ",");

   if(fileHandle == INVALID_HANDLE)
   {
      PrintFormat("Failed to create file: Error %d", GetLastError());
      return;
   }

   // Write header
   string header = "Pass,Score,Param1,Param2,Param3,Param4,Profit,ProfitFactor,";
   header += "RecoveryFactor,SharpeRatio,Trades,Drawdown,ExpectedPayoff";

   FileWrite(fileHandle, header);

   // Write data rows
   FrameFilter("CustomOptimization", 0);

   double value;
   long id;
   string name;
   long pass;
   double data[];

   int rowCount = 0;

   while(FrameNext(value, id, name, pass))
   {
      // Get parameters
      int paramCount = (int)MQL5InfoInteger(MQL5_INPUT_PARAMETERS);
      double params[];
      ArrayResize(params, paramCount);
      FrameInputs(params);

      // Get metrics
      FrameOutputs(data);

      // Build row string
      string row = StringFormat("%d,%.4f", pass, value);

      for(int i = 0; i < paramCount; i++)
      {
         row += StringFormat(",%.2f", params[i]);
      }

      // Add metrics (starting from index 1, index 0 is the score)
      for(int i = 1; i < ArraySize(data); i++)
      {
         row += StringFormat(",%.2f", data[i]);
      }

      FileWrite(fileHandle, row);
      rowCount++;
   }

   FileClose(fileHandle);

   PrintFormat("Exported %d rows to %s", rowCount, filename);
}
```

---

## Best Practices

### 1. **Frame Naming and IDs**

Use descriptive names and meaningful IDs for better organization:

```mql5
// Good: Descriptive names
FrameAdd("BalanceCurve", 1, value, data);
FrameAdd("TradeMetrics", 2, value, data);
FrameAdd("DrawdownAnalysis", 3, value, data);

// Filter by specific type
FrameFilter("TradeMetrics", 2);  // Only trade metrics

// Avoid: Generic names
FrameAdd("Data", 0, value, data);  // Hard to filter and identify
```

### 2. **Optimization Criterion Design**

Design criteria that balance multiple objectives:

```mql5
// Good: Balanced approach
double criterion = (profit * 0.4) + (recovery * 0.3) - (drawdown * 0.3);

// Bad: Single metric focus
double criterion = profit;  // Ignores risk, can produce dangerous results
```

### 3. **Filter Invalid Results Early**

```mql5
double OnTester()
{
   double profit = TesterStatistics(STAT_PROFIT);
   double trades = TesterStatistics(STAT_TRADES);

   // Early rejection
   if(trades < 10 || profit <= 0)
      return 0;  // Don't waste resources on invalid results

   // Calculate detailed metrics only for valid passes
   // ...
}
```

### 4. **Use OnTesterPass for Progress Tracking**

```mql5
void OnTesterPass()
{
   static int counter = 0;
   counter++;

   if(counter % 100 == 0)
   {
      PrintFormat("Progress: %d passes completed", counter);
   }
}
```

### 5. **Validate Frame Operations**

```mql5
// Always check return values
if(!FrameAdd("Metrics", 0, score, data))
{
   int error = GetLastError();
   PrintFormat("FrameAdd failed: Error %d", error);
}

if(!FrameNext(value, id, name))
{
   // Reached end of frames
}
```

### 6. **Memory Management**

```mql5
void ProcessFrames()
{
   double data[];

   FrameFirst();

   while(FrameNext(value, id, name))
   {
      // Resize before each read
      ArrayResize(data, 0);  // Clear previous data

      if(FrameOutputs(data))
      {
         // Process data
      }
   }
}
```

---

## Performance Considerations

### 1. **Minimize Frame Data Size**

Store only essential data to reduce memory and disk usage:

```mql5
// Good: Only summary statistics
double metrics[5];  // 5 key metrics per pass
FrameAdd("Summary", 0, score, metrics);

// Avoid: Storing full trade history
TradeData allTrades[];  // Could be thousands of records
FrameAdd("FullHistory", 0, score, allTrades);  // Too heavy
```

### 2. **FrameAdd Frequency**

Call FrameAdd() only once per optimization pass in OnTester():

```mql5
// Good: Single frame per pass
double OnTester()
{
   // Calculate all metrics
   double metrics[10];
   // ... fill metrics ...

   // Single frame add
   FrameAdd("PassResults", 0, score, metrics);

   return score;
}

// Avoid: Multiple calls
double OnTester()
{
   FrameAdd("Metric1", 1, val1, data1);  // Unnecessary overhead
   FrameAdd("Metric2", 2, val2, data2);
   FrameAdd("Metric3", 3, val3, data3);

   return score;
}
```

### 3. **Efficient Frame Iteration**

Use appropriate iteration patterns:

```mql5
// For reading all frames (unordered)
void ProcessAllFrames()
{
   FrameFirst();
   while(FrameNext(value, id, name))
   {
      // Process frame
   }
}

// For reading specific frames only
void ProcessSpecificFrames()
{
   FrameFilter("ImportantData", 1);  // Filter first
   while(FrameNext(value, id, name))
   {
      // Process only filtered frames
   }
}
```

### 4. **OnTesterPass Optimization**

Keep OnTesterPass() lightweight:

```mql5
// Good: Simple progress tracking
void OnTesterPass()
{
   static int count = 0;
   if(++count % 100 == 0)
      PrintFormat("%d frames processed", count);
}

// Avoid: Heavy processing
void OnTesterPass()
{
   // Don't do complex analysis here - it slows down optimization
   ComplexStatisticalAnalysis();  // Too heavy for real-time
}
```

---

## MQL5 Cloud Network Limits

When running optimizations in the **MQL5 Cloud Network**, be aware of strict limits:

### **Critical Limits:**
- **Maximum disk write:** 4 GB
- **Maximum RAM usage:** 4 GB
- **Consequence:** If exceeded, agent fails but you're still charged for computation time

### **Best Practices for Cloud Optimization:**

**1. Disable File Operations During Optimization:**
```mql5
bool fileOperationsAllowed = true;

// Check if running in optimization
if(MQLInfoInteger(MQL_OPTIMIZATION) || MQLInfoInteger(MQL_FORWARD))
{
   fileOperationsAllowed = false;
}

// Only use file operations when allowed
if(fileOperationsAllowed)
{
   handle = FileOpen(...);
   // ... file operations ...
}
```

**2. Send Frames Without Writing to Disk:**
```mql5
double OnTester()
{
   double data[100];
   // ... fill data ...

   // Good: Send frame, no file operations
   FrameAdd("CloudData", 0, score, data);

   // Avoid: File writes in cloud optimization
   // FileOpen("results.bin", FILE_WRITE);  // Don't do this!

   return score;
}
```

**3. Monitor Memory Usage:**
```mql5
// Check available memory before large operations
long memAvailable = MQLInfoInteger(MQL_MEMORY_AVAILABLE);
long memUsed = MQLInfoInteger(MQL_MEMORY_USED);

if(memAvailable < 100 * 1024 * 1024)  // Less than 100 MB
{
   Print("Warning: Low memory available");
}
```

**4. Limit Frame Data Size:**
```mql5
// For cloud optimization, keep frames small
#define MAX_FRAME_SIZE 1000  // Limit data points

double OnTester()
{
   double data[MAX_FRAME_SIZE];
   int actualSize = CalculateMetrics(data, MAX_FRAME_SIZE);

   // Trim array to actual size
   ArrayResize(data, actualSize);

   FrameAdd("CloudOpt", 0, score, data);
   return score;
}
```

---

## See Also

- **[Tester Functions](common_functions.md#tester-functions)** - TesterStatistics(), TesterStop()
- **[Event Handlers](event_handlers.md)** - OnTester, OnTesterPass, OnTesterInit, OnTesterDeinit
- **[Runtime Environment](runtime.md)** - MQL5 program execution and testing modes
- **[Account Information](account_info.md)** - Account properties and statistics
- **[Check Functions](checkup.md)** - IsTesting(), IsOptimization(), MQL5InfoInteger()
- **[Trading Functions](trading_functions.md)** - Order and position management
- **[Math Functions](math.md)** - Statistical and mathematical functions for calculations

---

**Official Documentation:** [Working with Optimization Results](https://www.mql5.com/en/docs/optimization_frames)

**Related Articles:**
- [Custom Optimization Criteria](https://www.mql5.com/en/articles/746)
- [Sending Data Frames from Agents](https://www.mql5.com/en/book/automation/tester/tester_frameadd)
- [Getting Data Frames in Terminal](https://www.mql5.com/en/book/automation/tester/tester_framenext)
