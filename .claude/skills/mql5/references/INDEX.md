# MQL5 Documentation Index

**Source:** https://www.mql5.com/en/docs
**Last Updated:** 2025-02-01

This index provides comprehensive navigation to all MQL5 reference documentation available in this skill. Use this as your main hub for finding specific MQL5 topics, functions, and concepts.

---

## Quick Navigation

- [Language Fundamentals](#language-fundamentals) - Syntax, types, operators, functions, OOP
- [Trading Functions](#trading-functions) - Order, position, and history management
- [Standard Library](#standard-library) - Ready-to-use classes and components
- [Market Data & Charts](#market-data--charts) - Prices, indicators, timeseries
- [Advanced Features](#advanced-features) - OpenCL, DirectX, ONNX, databases

---

## Table of Contents

1. [Language Fundamentals](#language-fundamentals)
   - [Basics & Syntax](#basics--syntax)
   - [Data Types](#data-types)
   - [Operators & Operations](#operators--operations)
   - [Functions & Methods](#functions--methods)
   - [Object-Oriented Programming](#object-oriented-programming)
   - [Strings & Arrays](#strings--arrays)
   - [Preprocessor & Runtime](#preprocessor--runtime)

2. [Trading Functions](#trading-functions)
   - [Order Management](#order-management)
   - [Position Management](#position-management)
   - [Trade History](#trade-history)
   - [Trade Calculations](#trade-calculations)
   - [Trade Classes](#trade-classes)

3. [Market Data & Charts](#market-data--charts)
   - [Market Information](#market-information)
   - [Account Information](#account-information)
   - [Timeseries & Access](#timeseries--access)
   - [Chart Operations](#chart-operations)
   - [Technical Indicators](#technical-indicators)
   - [Custom Indicators](#custom-indicators)

4. [Standard Library](#standard-library)
   - [Overview](#standard-library-overview)
   - [Collections & Data Structures](#collections--data-structures)
   - [String & File Operations](#string--file-operations)
   - [Graphics & Charts](#graphics--charts)
   - [Trading & Strategy](#trading--strategy)
   - [UI Controls](#ui-controls)

5. [Events & Programs](#events--programs)
   - [Program Types](#program-types)
   - [Event Handling](#event-handling)
   - [Program Lifecycle](#program-lifecycle)

6. [Advanced Features](#advanced-features)
   - [Mathematics & Statistics](#mathematics--statistics)
   - [Parallel Computing](#parallel-computing)
   - [Machine Learning](#machine-learning)
   - [Network & Integration](#network--integration)
   - [Graphics & Visualization](#graphics--visualization)

7. [Utilities](#utilities)
   - [Conversion Functions](#conversion-functions)
   - [Date & Time](#date--time)
   - [File Operations](#file-operations-1)
   - [Common Functions](#common-functions)

8. [Specialized Topics](#specialized-topics)
   - [Custom Symbols](#custom-symbols)
   - [Economic Calendar](#economic-calendar)
   - [Trade Signals](#trade-signals)
   - [Verification](#verification)

---

## Language Fundamentals

### Basics & Syntax

- **[basics.md](basics.md)** - Language fundamentals overview, syntax, and basic concepts
- **[language_basics.md](language_basics.md)** - Comprehensive syntax guide with data types, operators, functions, OOP
- **[runtime.md](runtime.md)** - MQL5 program execution, compilation, and lifecycle
- **[mql5_programs.md](mql5_programs.md)** - Program types (EA, indicators, scripts, services) and behavior

### Data Types

- **[types.md](types.md)** - Complete MQL5 data type reference
- **[constants_enums.md](constants_enums.md)** - Constants, enumerations, and predefined values
- **[constants_structures.md](constants_structures.md)** - Predefined constants and data structures
- **[variables.md](variables.md)** - Variable declaration, scope, and usage

### Operators & Operations

- **[operators.md](operators.md)** - Language operators (arithmetic, logical, bitwise)
- **[operations.md](operations.md)** - Operations and expressions
- **[math.md](math.md)** - Mathematical functions and ALGLIB integration

### Functions & Methods

- **[function.md](function.md)** - Function definitions, parameters, and return values

### Object-Oriented Programming

- **[oop.md](oop.md)** - Object-oriented programming concepts (classes, inheritance, polymorphism)

### Strings & Arrays

- **[strings.md](strings.md)** - String functions and manipulation
- **[arrays.md](arrays.md)** - Array operations and functions
- **[array_functions.md](array_functions.md)** - Complete array function reference
- **[matrix_and_vector_methods.md](matrix_and_vector_methods.md)** - Matrix and vector operations (modern MQL5)
- **[matrix_vector_methods.md](matrix_vector_methods.md)** - Alternative matrix/vector methods reference

### Preprocessor & Runtime

- **[preprocessor.md](preprocessor.md)** - Preprocessor directives (#define, #include, #property)
- **[runtime.md](runtime.md)** - Runtime environment and program execution

---

## Trading Functions

### Order Management

- **[trading_functions.md](trading_functions.md)** - Complete trading functions reference
- **[trading.md](trading.md)** - Trading operations overview
- **[order_functions.md](order_functions.md)** - Order-specific functions
- **[trade_actions.md](trade_actions.md)** - Detailed trade action types and parameters
- **[trading_constants.md](trading_constants.md)** - Trading-related constants and enumerations

#### Individual Order Functions

- **[OrderCalcMargin](ordercalcmargin.md)** - Calculate required margin for order
- **[OrderCalcProfit](ordercalcprofit.md)** - Calculate profit for order
- **[OrderCheck](ordercheck.md)** - Check funds sufficiency for trade
- **[OrderSend](ordersend.md)** - Send trade request to server
- **[OrderSendAsync](ordersendasync.md)** - Send async trade request
- **[OrdersTotal](orderstotal.md)** - Get number of orders
- **[OrderGetTicket](ordergetticket.md)** - Get order ticket by index
- **[OrderSelect](orderselect.md)** - Select order for further operations
- **[OrderGetDouble](ordergetdouble.md)** - Get order double property
- **[OrderGetInteger](ordergetinteger.md)** - Get order integer property
- **[OrderGetString](ordergetstring.md)** - Get order string property

### Position Management

- **[PositionsTotal](positionstotal.md)** - Get number of open positions
- **[PositionGetSymbol](positiongetsymbol.md)** - Get symbol of position
- **[PositionSelect](positionselect.md)** - Select position by index
- **[PositionSelectByTicket](positionselectbyticket.md)** - Select position by ticket
- **[PositionGetDouble](positiongetdouble.md)** - Get position double property
- **[PositionGetInteger](positiongetinteger.md)** - Get position integer property
- **[PositionGetString](positiongetstring.md)** - Get position string property
- **[PositionGetTicket](positiongetticket.md)** - Get position ticket

### Trade History

- **[HistorySelect](historyselect.md)** - Select history by date range
- **[HistorySelectByPosition](historyselectbyposition.md)** - Select history by position ID
- **[HistoryOrderSelect](historyorderselect.md)** - Select historical order
- **[HistoryOrdersTotal](historyorderstotal.md)** - Get count of historical orders
- **[HistoryOrderGetTicket](historyordergetticket.md)** - Get historical order ticket
- **[HistoryOrderGetDouble](historyordergetdouble.md)** - Get historical order double property
- **[HistoryOrderGetInteger](historyordergetinteger.md)** - Get historical order integer property
- **[HistoryOrderGetString](historyordergetstring.md)** - Get historical order string property
- **[HistoryDealSelect](historydealselect.md)** - Select historical deal
- **[HistoryDealsTotal](historydealstotal.md)** - Get count of historical deals
- **[HistoryDealGetTicket](historydealgetticket.md)** - Get historical deal ticket
- **[HistoryDealGetDouble](historydealgetdouble.md)** - Get historical deal double property
- **[HistoryDealGetInteger](historydealgetinteger.md)** - Get historical deal integer property
- **[HistoryDealGetString](historydealgetstring.md)** - Get historical deal string property

### Trade Calculations

See individual functions above under Order Management.

### Trade Classes (Standard Library)

- **[trade.md](trade.md)** - CTrade class and related trading functionality
- **[trade_signals.md](trade_signals.md)** - Trade signal management and copying

---

## Market Data & Charts

### Market Information

- **[market_info.md](market_info.md)** - Symbol properties and market information
- **[timeseries_access.md](timeseries_access.md)** - Access price data and timeseries

### Account Information

- **[account_info.md](account_info.md)** - Account data and properties
- **[account_information.md](account_information.md)** - Alternative account information reference

### Timeseries & Access

- **[timeseries_access.md](timeseries_access.md)** - Price data and indicator buffer access

### Chart Operations

- **[chart_operations.md](chart_operations.md)** - Chart manipulation and management
- **[charts.md](charts.md)** - Chart classes and operations (Standard Library)
- **[chart_objects.md](chart_objects.md)** - Graphical objects on charts

### Technical Indicators

- **[technical_indicators.md](technical_indicators.md)** - Built-in technical indicator functions
- **[indicators.md](indicators.md)** - Technical indicator classes (Standard Library)

### Custom Indicators

- **[custom_indicators.md](custom_indicators.md)** - Custom indicator development guide
- **[indicators.md](indicators.md)** - Custom indicator overview

---

## Standard Library

### Standard Library Overview

- **[standard_library.md](standard_library.md)** - Standard library overview and organization

### Collections & Data Structures

- **[datastructures.md](datastructures.md)** - Array, list, and stack data structures
- **[generic.md](generic.md)** - Generic collection classes (CArrayObj, CList, CMap)

### String & File Operations

- **[strings.md](strings.md)** - String manipulation classes (CString, CStringArray)
- **[files.md](files.md)** - File operation classes (CFile, CFileBin, CFileTxt)

### Graphics & Charts

- **[canvas.md](canvas.md)** - Custom graphics and canvas drawing (CCanvas)
- **[graphics.md](graphics.md)** - Scientific chart visualization (CGraphic)
- **[charts.md](charts.md)** - Price chart classes (CChart, CChartObjectInfo)
- **[chart_objects.md](chart_objects.md)** - Chart object wrapper classes

### Trading & Strategy

- **[trade.md](trade.md)** - Trading functionality classes (CTrade, COrderInfo, CPositionInfo)
- **[expert.md](expert.md)** - Expert advisor strategy classes (CExpert, CExpertSignal)
- **[indicators.md](indicators.md)** - Technical indicator classes

### UI Controls

- **[controls.md](controls.md)** - UI controls and dialog classes (CDialog, CButton, CEdit)

---

## Events & Programs

### Program Types

- **[mql5_programs.md](mql5_programs.md)** - EA, indicators, scripts, and services
- **[runtime.md](runtime.md)** - Program execution and lifecycle

### Event Handling

- **[event_handlers.md](event_handlers.md)** - Event handler functions (OnInit, OnTick, OnDeinit, etc.)
- **[event_handling.md](event_handling.md)** - Event handling mechanisms

### Program Lifecycle

- **[runtime.md](runtime.md)** - Compilation, execution, and termination

---

## Advanced Features

### Mathematics & Statistics

- **[mathematics.md](mathematics.md)** - Standard Library math functions, statistics, fuzzy logic
- **[matrix_and_vector_methods.md](matrix_and_vector_methods.md)** - Matrix/vector operations
- **[math.md](math.md)** - Mathematical functions and ALGLIB

### Parallel Computing

- **[working_with_opencl.md](working_with_opencl.md)** - OpenCL GPU computing

### Machine Learning

- **[onnx_models.md](onnx_models.md)** - ONNX model integration for ML

### Network & Integration

- **[network_functions.md](network_functions.md)** - Web requests and network operations
- **[python_integration.md](python_integration.md)** - Python API integration
- **[working_with_databases.md](working_with_databases.md)** - SQLite database operations

### Graphics & Visualization

- **[working_with_directx.md](working_with_directx.md)** - DirectX 11 3D graphics
- **[canvas.md](canvas.md)** - Custom graphics and canvas
- **[graphics.md](graphics.md)** - Scientific visualization

---

## Utilities

### Conversion Functions

- **[conversion_functions.md](conversion_functions.md)** - Type conversion functions

### Date & Time

- **[date_time.md](date_time.md)** - Date and time functions

### File Operations

- **[file_operations.md](file_operations.md)** - File I/O and CSV handling
- **[files.md](files.md)** - Standard Library file classes

### Common Functions

- **[checkup.md](checkup.md)** - MQL5 program verification functions

---

## Specialized Topics

### Custom Symbols

- **[custom_symbols.md](custom_symbols.md)** - Custom symbol creation and management

### Economic Calendar

- **[economic_calendar.md](economic_calendar.md)** - Economic calendar functions and events

### Trade Signals

- **[trade_signals.md](trade_signals.md)** - Trade signal management and copying

### Verification

- **[checkup.md](checkup.md)** - Program verification and testing

### Graphical Objects

- **[objects.md](objects.md)** - Graphical object creation and management

---

## Documentation Status

### ✅ Completed (95+ files)

#### Language Fundamentals (18 files)
1. basics.md
2. language_basics.md
3. runtime.md
4. mql5_programs.md
5. types.md
6. constants_enums.md
7. constants_structures.md
8. variables.md
9. operators.md
10. operations.md
11. math.md
12. function.md
13. oop.md
14. strings.md
15. arrays.md
16. array_functions.md
17. matrix_and_vector_methods.md
18. matrix_vector_methods.md
19. preprocessor.md

#### Trading Functions (41 files)
20. trading_functions.md
21. trading.md
22. order_functions.md
23. trade_actions.md
24. trading_constants.md
25. ordercalcmargin.md
26. ordercalcprofit.md
27. ordercheck.md
28. ordersend.md
29. ordersendasync.md
30. orderstotal.md
31. ordergetticket.md
32. orderselect.md
33. ordergetdouble.md
34. ordergetinteger.md
35. ordergetstring.md
36. positionstotal.md
37. positiongetsymbol.md
38. positionselect.md
39. positionselectbyticket.md
40. positiongetdouble.md
41. positiongetinteger.md
42. positiongetstring.md
43. positiongetticket.md
44. historyselect.md
45. historyselectbyposition.md
46. historyorderselect.md
47. historyorderstotal.md
48. historyordergetticket.md
49. historyordergetdouble.md
50. historyordergetinteger.md
51. historyordergetstring.md
52. historydealselect.md
53. historydealstotal.md
54. historydealgetticket.md
55. historydealgetdouble.md
56. historydealgetinteger.md
57. historydealgetstring.md
58. trade.md
59. trade_signals.md

#### Market Data & Charts (10 files)
60. market_info.md
61. account_info.md
62. account_information.md
63. timeseries_access.md
64. chart_operations.md
65. charts.md
66. chart_objects.md
67. technical_indicators.md
68. indicators.md
69. custom_indicators.md

#### Standard Library (13 files)
70. standard_library.md
71. datastructures.md
72. generic.md
73. strings.md
74. files.md
75. canvas.md
76. graphics.md
77. charts.md
78. chart_objects.md
79. trade.md
80. expert.md
81. indicators.md
82. controls.md

#### Events & Programs (3 files)
83. event_handlers.md
84. event_handling.md
85. runtime.md

#### Advanced Features (8 files)
86. mathematics.md
87. matrix_and_vector_methods.md
88. working_with_opencl.md
89. onnx_models.md
90. network_functions.md
91. python_integration.md
92. working_with_databases.md
93. working_with_directx.md

#### Utilities (6 files)
94. conversion_functions.md
95. date_time.md
96. file_operations.md
97. checkup.md

#### Specialized Topics (5 files)
98. custom_symbols.md
99. economic_calendar.md
100. trade_signals.md
101. objects.md

### 📊 Coverage Statistics

- **Total Files:** 95+
- **Main Sections Covered:** 8
- **Subsections Covered:** 40+
- **Individual Function References:** 40+ (trading functions)
- **Standard Library Classes:** 13 categories

### ⏳ Pending Enhancements

While all major files exist, some may benefit from:
- Enhanced code examples
- Cross-references between related topics
- Consistent formatting across all files
- TOC generation for longer files
- Additional use case examples

---

## Usage Notes

1. **File Format:** All files are in Markdown format with proper syntax highlighting
2. **Cross-References:** Many files reference related topics using relative links
3. **Source URLs:** Each file typically includes source URL for official documentation
4. **Searchability:** Use your editor's search function to find specific functions or topics
5. **Updates:** This index is updated as new documentation is added

## Contributing

When adding new documentation files:
1. Update this INDEX.md with the new file in the appropriate section
2. Ensure proper markdown formatting with H1, H2, H3 hierarchy
3. Include code examples with language tags (```mql5)
4. Add cross-references to related topics
5. Update the Documentation Status section

---

**Official Documentation:** https://www.mql5.com/en/docs
**MQL5 Community:** https://www.mql5.com/en/forum
