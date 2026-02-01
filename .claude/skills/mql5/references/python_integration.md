---
title: Python Integration
source: https://www.mql5.com/en/docs/python_metatrader5
fetched: 2025-02-01
category: Advanced
---

# Python Integration

## Table of Contents
- [Overview](#overview)
- [MQL5 Overview](#mql5-overview)
- [Python Overview](#python-overview)
- [MetaTrader Python Package](#metatrader-python-package)
- [Example Usage](#example-usage)
- [Key Features](#key-features)
- [Installation](#installation)
- [See Also](#see-also)

## Overview

MQL5 is designed for the development of high-performance trading applications in the financial markets and is unparalleled among other specialized languages used in algorithmic trading. Python is a modern high-level programming language for developing scripts and applications with extensive libraries for machine learning, process automation, and data analysis.

## Documentation Content

### MQL5 Overview

MQL5 is designed for the development of high-performance trading applications in the financial markets and is unparalleled among other specialized languages used in the algorithmic trading. The syntax and speed of MQL5 programs are very close to C++, there is support for OpenCL and integration with MS Visual Studio. Statistics, fuzzy logic and ALGLIB libraries are available as well. MetaEditor development environment features native support for .NET libraries with "smart" functions import eliminating the need to develop special wrappers. Third-party C++ DLLs can also be used. C++ source code files (CPP and H) can be edited and compiled into DLL directly from the editor.

### Python Overview

Python is a modern high-level programming language for developing scripts and applications. It contains multiple libraries for machine learning, process automation, as well as data analysis and visualization.

### MetaTrader Python Package

MetaTrader package for Python is designed for convenient and fast obtaining of exchange data via interprocessor communication directly from the MetaTrader 5 terminal. The data received this way can be further used for statistical calculations and machine learning.

### Example Usage

```python
from datetime import datetime
import matplotlib.pyplot as plt
import pandas as pd
from pandas.plotting import register_matplotlib_converters
register_matplotlib_converters()
import MetaTrader5 as mt5

# connect to MetaTrader 5
if not mt5.initialize():
    print("initialize() failed")
    mt5.shutdown()

# request connection status and parameters
print(mt5.terminal_info())
# get data on MetaTrader 5 version
print(mt5.version())

# request 1000 ticks from EURAUD
euraud_ticks = mt5.copy_ticks_from("EURAUD", datetime(2020,1,28,13), 1000, mt5.COPY_TICKS_ALL)
# request ticks from AUDUSD within 2019.04.01 13:00 - 2019.04.02 13:00
audusd_ticks = mt5.copy_ticks_range("AUDUSD", datetime(2020,1,27,13), datetime(2020,1,28,13), mt5.COPY_TICKS_ALL)

# get bars from different symbols in a number of ways
eurusd_rates = mt5.copy_rates_from("EURUSD", mt5.TIMEFRAME_M1, datetime(2020,1,28,13), 1000)
eurgbp_rates = mt5.copy_rates_from_pos("EURGBP", mt5.TIMEFRAME_M1, 0, 1000)
eurcad_rates = mt5.copy_rates_range("EURCAD", mt5.TIMEFRAME_M1, datetime(2020,1,27,13), datetime(2020,1,28,13))

# shut down connection to MetaTrader 5
mt5.shutdown()

#DATA
print('euraud_ticks(', len(euraud_ticks), ')')
for val in euraud_ticks[:10]: print(val)

#PLOT
# create DataFrame out of the obtained data
ticks_frame = pd.DataFrame(euraud_ticks)
# convert time in seconds into the datetime format
ticks_frame['time']=pd.to_datetime(ticks_frame['time'], unit='s')
# display ticks on the chart
plt.plot(ticks_frame['time'], ticks_frame['ask'], 'r-', label='ask')
plt.plot(ticks_frame['time'], ticks_frame['bid'], 'b-', label='bid')

# display the legends
plt.legend(loc='upper left')
# add the header
plt.title('EURAUD ticks')
# display the chart
plt.show()
```

### Key Features

- Direct access to tick data
- Historical rate data retrieval
- Real-time data streaming
- Integration with pandas and numpy
- Support for machine learning libraries
- Easy data visualization

### Installation

```bash
pip install MetaTrader5
```

## See Also

- [Timeseries Access](timeseries_access.md) - Price data access
- [Market Information](market_info.md) - Symbol properties
- [Technical Indicators](technical_indicators.md) - Built-in indicators

**Official Documentation:** [MQL5 Python Integration](https://www.mql5.com/en/docs/python_metatrader5)