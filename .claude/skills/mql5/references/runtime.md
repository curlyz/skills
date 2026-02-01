# MQL5 Programs

**URL:** https://www.mql5.com/en/docs/runtime
**Title:** Documentation on MQL5: MQL5 programs
**Description:** For the mql5-program to operate, it must be compiled (Compile button or F7 key). Compilation should pass without errors (some warnings are possible; they should be analyzed). At this process, an executable file with the same name and with EX5 extension must be created in the corresponding directory, terminal_dir\\MQL5\\Experts, terminal_dir\\MQL5\\indicators or terminal_dir\\MQL5\\scripts. This file can be run.

## Overview

For the mql5-program to operate, it must be compiled (Compile button or F7 key). Compilation should pass without errors (some warnings are possible; they should be analyzed). At this process, an executable file with the same name and with EX5 extension must be created in the corresponding directory:
- `terminal_dir\\MQL5\\Experts`
- `terminal_dir\\MQL5\\indicators`
- `terminal_dir\\MQL5\\scripts`

This file can be run.

## Operating Features

Operating features of MQL5 programs are described in the following sections:

- **Program running** – order of calling predefined event-handlers.
- **Testing trading strategies** – operating features of MQL5 programs in the Strategy Tester.
- **Client terminal events** – description of events, which can be processed in programs.
- **Call of imported functions** – description order, allowed parameters, search details and call agreement for imported functions.
- **Runtime errors** – getting information about runtime and critical errors.

## Program Types and Behavior

### Expert Advisors, Custom Indicators, and Scripts

Expert Advisors, custom indicators and scripts are attached to one of opened charts by Drag'n'Drop method from the Navigator window.

### Expert Advisors

For an Expert Advisor to stop operating, it should be removed from a chart:
1. Select "Expert list" in chart context menu
2. Select an Expert Advisor from list
3. Click "Remove" button

Operation of Expert Advisors is also affected by the state of the "AutoTrading" button.

**Custom indicators and Expert Advisors work until they are explicitly removed from a chart**; information about attached Expert Advisors and Indicators is saved between client terminal sessions.

### Custom Indicators

In order to stop a custom indicator, it should be removed from a chart. Like Expert Advisors, custom indicators work until explicitly removed, and information about attached indicators is saved between sessions.

### Scripts

Scripts are executed once and are deleted automatically upon:
- Operation completion
- Change of the current chart state
- Client terminal shutdown

After the restart of the client terminal scripts are not started, because the information about them is not saved.

### Services

Services do not require to be bound to a chart to work and are designed to perform auxiliary functions. For example, in a service, you can:
- Create a custom symbol
- Open its chart
- Receive data for it in an endless loop using the network functions
- Constantly update it

## Limits

Maximum one Expert Advisor, one script and unlimited number of indicators can operate in one chart.
