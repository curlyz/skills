# Technical Indicators

**Source:** https://www.mql5.com/en/docs/indicators

## Overview

All functions like iMA, iAC, iMACD, iIchimoku etc. create a copy of the corresponding technical indicator in the global cache of the client terminal. If a copy of the indicator with such parameters already exists, the new copy is not created, and the counter of references to the existing copy increases.

## Usage Pattern

These functions return the **handle** of the appropriate copy of the indicator. Using this handle, you can receive data calculated by the corresponding indicator through the `CopyBuffer()` function.

### Important Notes

1. **Creation Time**: You can't refer to the indicator data right after creation, because calculation requires some time
2. **Best Practice**: Create indicator handles in `OnInit()` function
3. **Handle Reuse**: Repeated calls with same parameters don't increase reference counter multiple times
4. **Cleanup**: Use `IndicatorRelease()` to free memory when no longer needed

### Universal Method

There's a universal method for creating any technical indicator using `IndicatorCreate()` function:

```mql5
int IndicatorCreate(
    const string symbol,              // symbol name
    ENUM_TIMEFRAMES period,           // timeframe
    ENUM_INDICATOR indicator_type,    // indicator type
    int           inputs_cnt,         // number of input parameters
    const MqlParam& inputs_params[]   // array of parameters
);
```

## Common Parameters

All indicator functions have at least 2 parameters:
- **symbol**: `NULL` means current symbol
- **period**: `0` means current timeframe

## Data Access

Use `CopyBuffer()` function to retrieve indicator data:

```mql5
double buffer[];
int handle = iMA(Symbol(), Period(), 20, 0, MODE_SMA, PRICE_CLOSE);

// Copy indicator values to array
CopyBuffer(handle, 0, 0, 100, buffer);
```

## Custom Indicators

Function `iCustom()` creates a custom indicator and returns its handle if successfully created. Custom indicators can contain up to 512 indicator buffers.

## Available Indicators

### Trend Indicators
- **iMA** - Moving Average
- **iEMA** - Exponential Moving Average
- **iSMA** - Simple Moving Average
- **iTMA** - Triangular Moving Average
- **iWMA** - Weighted Moving Average
- **iADX** - Average Directional Movement Index
- **iATR** - Average True Range

### Oscillators
- **iMACD** - Moving Average Convergence Divergence
- **iRSI** - Relative Strength Index
- **iStochastic** - Stochastic Oscillator
- **iCCI** - Commodity Channel Index
- **iMomentum** - Momentum
- **iBearsPower** - Bears Power
- **iBullsPower** - Bulls Power
- **iAO** - Awesome Oscillator
- **iAC** - Accelerator Oscillator

### Bill Williams Indicators
- **iAO** - Awesome Oscillator
- **iAC** - Accelerator Oscillator
- **iFractals** - Fractals
- **iAlligator** - Alligator
- **iGator** - Gator Oscillator
- **iBWMFI** - Market Facilitation Index

### Other Indicators
- **iBands** - Bollinger Bands
- **iEnvelopes** - Envelopes
- **iForce** - Force Index
- **iMFI** - Money Flow Index
- **iOBV** - On Balance Volume
- **iOsMA** - Oscillator of Moving Average
- **iRVI** - Relative Vigor Index
- **iSAR** - Parabolic SAR
- **iStandardDeviation** - Standard Deviation
- **iDEMA** - Double Exponential Moving Average
- **iTEMA** - Triple Exponential Moving Average
- **iWPR** - Williams' Percent Range

## Example Usage

```mql5
// In OnInit()
int ma_handle;
int rsi_handle;

int OnInit()
{
    // Create indicators
    ma_handle = iMA(Symbol(), Period(), 20, 0, MODE_SMA, PRICE_CLOSE);
    if(ma_handle == INVALID_HANDLE)
    {
        Print("Failed to create MA indicator");
        return INIT_FAILED;
    }

    rsi_handle = iRSI(Symbol(), Period(), 14, PRICE_CLOSE);
    if(rsi_handle == INVALID_HANDLE)
    {
        Print("Failed to create RSI indicator");
        return INIT_FAILED;
    }

    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
    // Release indicator handles
    if(ma_handle != INVALID_HANDLE)
        IndicatorRelease(ma_handle);
    if(rsi_handle != INVALID_HANDLE)
        IndicatorRelease(rsi_handle);
}

void OnTick()
{
    double ma_buffer[];
    double rsi_buffer[];

    // Copy indicator values
    if(CopyBuffer(ma_handle, 0, 0, 3, ma_buffer) < 0)
    {
        Print("Failed to copy MA values");
        return;
    }

    if(CopyBuffer(rsi_handle, 0, 0, 3, rsi_buffer) < 0)
    {
        Print("Failed to copy RSI values");
        return;
    }

    // Use indicator values
    double current_ma = ma_buffer[0];
    double current_rsi = rsi_buffer[0];

    // Your trading logic here
}
```

## See Also

- [MQL5 Reference - Technical Indicators](https://www.mql5.com/en/docs/indicators)
- [Custom Indicators](https://www.mql5.com/en/docs/customind)
- [CopyBuffer Function](https://www.mql5.com/en/docs/series/copyrates)
