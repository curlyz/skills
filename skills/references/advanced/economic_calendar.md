# Economic Calendar

The MQL5 Economic Calendar API provides access to fundamental economic data, news events, and macroeconomic indicators. This allows Expert Advisors and indicators to react to scheduled economic events.

## Overview

The Economic Calendar in MetaTrader 5 provides:
- **Scheduled economic releases** (CPI, NFP, GDP, interest rates, etc.)
- **Event values** (actual, forecast, previous)
- **Event impact levels** (low, medium, high)
- **Country-specific data**
- **Historical event data**

## Core Functions

### MqlCalendarValue Structure

Stores economic event values:

```mql5
struct MqlCalendarValue {
    datetime             time;           // Event release time
    long                 event_id;       // Event ID in the calendar
    long                 country_id;     // Country ID
    ENUM_CALENDAR_EVENT_UNIT     unit;   // Unit of measurement
    ENUM_CALENDAR_EVENT_IMPORTANCE importance; // Importance level
    ENUM_CALENDAR_EVENT_TYPE     type;   // Event type
    long                 source_id;      // Data source ID
    long                 reference;      // Reference (usually the period the data refers to)
    double               actual;         // Actual value
    double               forecast;       // Forecast value
    double               previous;       // Previous value
    double               revised;        // Revised previous value
};
```

### MqlCalendarEvent Structure

Stores event metadata:

```mql5
struct MqlCalendarEvent {
    long                 event_id;       // Unique event ID
    ENUM_CALENDAR_EVENT_TYPE     type;   // Event type
    ENUM_CALENDAR_EVENT_IMPORTANCE importance; // Importance level
    long                 country_id;     // Country ID
    ENUM_CALENDAR_EVENT_UNIT     unit;   // Unit of measurement
    string               name;           // Event name
    datetime             next_time;      // Next release time
    datetime             previous_time;  // Previous release time
    double               next_time_utc;  // Next time in UTC
    double               previous_time_utc; // Previous time in UTC
    long                 frequency;      // Release frequency
    long                 source_id;      // Data source ID
};
```

### MqlCalendarCountry Structure

Country information:

```mql5
struct MqlCalendarCountry {
    long                 id;             // Unique country ID
    string               name;           // Country name
    string               code;           // ISO country code (e.g., "US", "JP", "DE")
    string               currency;       // Currency code
    string               flag_url;       // URL of country flag image
};
```

## Calendar Functions

### CalendarValueByIndex
```mql5
bool CalendarValueByIndex(
   MqlCalendarValue& value,  // Reference to value structure
   int               index   // Index in value list
);
```

Retrieves event value by index.

**Example:**
```mql5
// Get all calendar values
int total = CalendarValueHistory();
Print("Total calendar values: ", total);

// Retrieve first value
MqlCalendarValue value;
if(CalendarValueByIndex(value, 0)) {
    Print("Event ID: ", value.event_id);
    Print("Actual: ", value.actual);
    Print("Forecast: ", value.forecast);
}
```

### CalendarValueHistory
```mql5
int CalendarValueHistory(
   MqlCalendarValue& values[],          // Array to store values
   datetime             from_date = 0,   // Start date
   datetime             to_date = 0,     // End date
   const string         country = "",    // Country filter (ISO code)
   uint                 event_id = 0     // Event ID filter
);
```

Retrieves historical economic event values.

**Parameters:**
- `values[]`: Array to store retrieved values
- `from_date`: Start date (0 = beginning of available data)
- `to_date`: End date (0 = current time)
- `country`: ISO country code filter (e.g., "US", "EU", "JP")
- `event_id`: Specific event ID filter

**Return:** Number of values retrieved

**Example:**
```mql5
// Get all US economic events for the past week
MqlCalendarValue values[];
datetime from = TimeCurrent() - PeriodSeconds(PERIOD_D1) * 7;
datetime to = TimeCurrent();

int count = CalendarValueHistory(values, from, to, "US");
Print("Found ", count, " US economic events");

for(int i = 0; i < count; i++) {
    Print(values[i].time, " - ", values[i].name);
    Print("  Actual: ", values[i].actual,
          " Forecast: ", values[i].forecast,
          " Previous: ", values[i].previous);
}
```

### CalendarValueHistoryByEvent
```mql5
int CalendarValueHistoryByEvent(
   ulong                event_id,        // Event ID
   MqlCalendarValue&    values[],        // Array to store values
   datetime             from_date = 0,   // Start date
   datetime             to_date = 0      // End date
);
```

Retrieves historical values for a specific event.

**Example:**
```mql5
// Get historical Non-Farm Payrolls data (assuming event_id = 840015)
MqlCalendarValue nfp_values[];
ulong nfp_event_id = 840015;

datetime from = StringToTime("2020.01.01");
datetime to = TimeCurrent();

int count = CalendarValueHistoryByEvent(nfp_event_id, nfp_values, from, to);

Print("NFP history: ", count, " releases");
for(int i = 0; i < count; i++) {
    Print(nfp_values[i].time, " - ",
          "Actual: ", nfp_values[i].actual,
          " Forecast: ", nfp_values[i].forecast);
}
```

### CalendarValueLast
```mql5
int CalendarValueLast(
   MqlCalendarValue& values[],          // Array to store values
   datetime             from_time = 0,   // Start time
   uint                 seconds = 0      // Duration in seconds
);
```

Retrieves recent calendar values.

**Example:**
```mql5
// Get economic events from last 24 hours
MqlCalendarValue recent_values[];
datetime from = TimeCurrent() - PeriodSeconds(PERIOD_D1);

int count = CalendarValueLast(recent_values, from);

for(int i = 0; i < count; i++) {
    if(recent_values[i].importance == CALENDAR_IMPORTANCE_HIGH) {
        Print("HIGH impact: ", recent_values[i].name);
        Print("  Actual: ", recent_values[i].actual,
              " vs Forecast: ", recent_values[i].forecast);
    }
}
```

### CalendarValueNext
```mql5
int CalendarValueNext(
   MqlCalendarValue& values[],          // Array to store values
   ulong                seconds = 86400 // Lookahead period in seconds (default: 1 day)
);
```

Retrieves upcoming economic events.

**Example:**
```mql5
// Get upcoming events for next 7 days
MqlCalendarValue upcoming[];
int count = CalendarValueNext(upcoming, 7 * 24 * 3600);

Print("Upcoming events in next 7 days: ", count);

for(int i = 0; i < count; i++) {
    Print(TimeToString(upcoming[i].time, TIME_DATE|TIME_MINUTES),
          " - ", upcoming[i].name);
    Print("  Importance: ", EnumToString(upcoming[i].importance));
    Print("  Forecast: ", upcoming[i].forecast);
}
```

### CalendarEventByIndex
```mql5
bool CalendarEventByIndex(
   MqlCalendarEvent& event,             // Reference to event structure
   int                index             // Index in event list
);
```

Retrieves event metadata by index.

**Example:**
```mql5
// Get all available events
int total = CalendarValueHistory();
MqlCalendarEvent event;

// Access first event
if(CalendarEventByIndex(event, 0)) {
    Print("Event: ", event.name);
    Print("Type: ", EnumToString(event.type));
    Print("Unit: ", EnumToString(event.unit));
}
```

### CalendarEventDescribe
```mql5
string CalendarEventDescribe(
   ulong event_id                       // Event ID
);
```

Returns a detailed description of an event.

**Example:**
```mql5
string description = CalendarEventDescribe(840015);
Print("Event description: ", description);
```

### CalendarCountryByIndex
```mql5
bool CalendarCountryByIndex(
   MqlCalendarCountry& country,         // Reference to country structure
   int                   index          // Index in country list
);
```

Retrieves country information by index.

**Example:**
```mql5
// Get all available countries
int total = CalendarValueHistory();
MqlCalendarCountry country;

// Access first country
if(CalendarCountryByIndex(country, 0)) {
    Print("Country: ", country.name);
    Print("Code: ", country.code);
    Print("Currency: ", country.currency);
}
```

## Enumerations

### ENUM_CALENDAR_EVENT_TYPE

```mql5
enum ENUM_CALENDAR_EVENT_TYPE {
    CALENDAR_EVENT_TYPE_NONE,           // Undefined
    CALENDAR_EVENT_TYPE_ELECTION,       // Election
    CALENDAR_EVENT_TYPE_SPEECH,         // Speech
    CALENDAR_EVENT_TYPE_HOLIDAY,        // Holiday
    CALENDAR_EVENT_TYPE_SUMMIT,         // Summit
    CALENDAR_EVENT_TYPE_OTHER,          // Other
    CALENDAR_EVENT_TYPE_INDICATOR,      // Economic indicator
    CALENDAR_EVENT_TYPE_MEETING         // Meeting
};
```

### ENUM_CALENDAR_EVENT_IMPORTANCE

```mql5
enum ENUM_CALENDAR_EVENT_IMPORTANCE {
    CALENDAR_IMPORTANCE_NONE,           // Undefined
    CALENDAR_IMPORTANCE_LOW,            // Low importance
    CALENDAR_IMPORTANCE_MODERATE,       // Moderate importance
    CALENDAR_IMPORTANCE_HIGH,           // High importance
    CALENDAR_IMPORTANCE_MEDIUM          // Medium importance
};
```

### ENUM_CALENDAR_EVENT_UNIT

```mql5
enum ENUM_CALENDAR_EVENT_UNIT {
    CALENDAR_EVENT_UNIT_NONE,           // Not set
    CALENDAR_EVENT_UNIT_INDEX,          // Index points
    CALENDAR_EVENT_UNIT_CURRENCY,       // Currency value
    CALENDAR_EVENT_UNIT_PERCENT,        // Percentage
    CALENDAR_EVENT_UNIT_CURRENCY_UNITS, // Currency units
    CALENDAR_EVENT_UNIT_PEOPLE,         // Number of people
    CALENDAR_EVENT_UNIT_VOLUME          // Volume
};
```

## Complete Examples

### Example 1: Economic News Dashboard

```mql5
//+------------------------------------------------------------------+
//| Economic News Dashboard                                          |
//+------------------------------------------------------------------+
#property indicator_chart_window
#property indicator_plots 0

input string InpCountries = "US,EU,JP";  // Comma-separated country codes
input int InpLookaheadDays = 7;          // Days to look ahead

//+------------------------------------------------------------------+
//| Custom indicator initialization function                          |
//+------------------------------------------------------------------+
int OnInit() {
    return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                        |
//+------------------------------------------------------------------+
void OnDeinit(const int reason) {
    Comment("");
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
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

    // Only update once per bar
    static datetime lastUpdate = 0;
    if(time[0] == lastUpdate) return rates_total;
    lastUpdate = time[0];

    // Get upcoming events
    MqlCalendarValue values[];
    int count = CalendarValueNext(values, InpLookaheadDays * 24 * 3600);

    // Filter by countries
    string countries[];
    StringSplit(InpCountries, ',', countries);

    string dashboard = "=== ECONOMIC CALENDAR ===\n\n";

    for(int i = 0; i < count; i++) {
        // Check country filter
        bool countryMatch = false;
        for(int c = 0; c < ArraySize(countries); c++) {
            if(values[i].country_code == countries[c]) {
                countryMatch = true;
                break;
            }
        }

        if(!countryMatch && ArraySize(countries) > 0) continue;

        // Format event
        string importance = "";
        switch(values[i].importance) {
            case CALENDAR_IMPORTANCE_HIGH: importance = "[HIGH] "; break;
            case CALENDAR_IMPORTANCE_MODERATE: importance = "[MED] "; break;
            case CALENDAR_IMPORTANCE_LOW: importance = "[LOW] "; break;
        }

        dashboard += TimeToString(values[i].time, TIME_DATE|TIME_MINUTES);
        dashboard += " " + importance + values[i].name + "\n";
        if(values[i].forecast != 0) {
            dashboard += "  Forecast: " + DoubleToString(values[i].forecast, 2) + "\n";
        }
        dashboard += "\n";
    }

    Comment(dashboard);
    return rates_total;
}
```

### Example 2: High-Impact Event Filter

```mql5
//+------------------------------------------------------------------+
//| Filter High-Impact Economic Events                              |
//+------------------------------------------------------------------+
void FilterHighImpactEvents() {
    MqlCalendarValue values[];

    // Get events for next 30 days
    int count = CalendarValueNext(values, 30 * 24 * 3600);

    Print("=== HIGH IMPACT ECONOMIC EVENTS ===");
    Print("Found ", count, " total events");

    int highCount = 0;
    for(int i = 0; i < count; i++) {
        if(values[i].importance == CALENDAR_IMPORTANCE_HIGH) {
            highCount++;

            Print("\nEvent #", highCount);
            Print("  Name: ", values[i].name);
            Print("  Date: ", TimeToString(values[i].time, TIME_DATE|TIME_MINUTES));
            Print("  Country: ", values[i].country_code);
            Print("  Forecast: ", values[i].forecast);
            Print("  Previous: ", values[i].previous);

            // Check for significant forecast deviation
            if(values[i].previous != 0 && values[i].forecast != 0) {
                double deviation = MathAbs(values[i].forecast - values[i].previous) /
                                  MathAbs(values[i].previous) * 100;
                Print("  Forecast deviation: ", DoubleToString(deviation, 2), "%");
            }
        }
    }

    Print("\nTotal high-impact events: ", highCount);
}
```

### Example 3: EA with Economic Event Awareness

```mql5
//+------------------------------------------------------------------+
//| Expert Advisor with Economic Event Management                   |
//+------------------------------------------------------------------+
#property strict

input int InpMinutesBeforeNews = 30;      // Minutes before news to pause trading
input int InpMinutesAfterNews = 30;       // Minutes after news to resume trading

bool m_tradingAllowed = true;
datetime m_lastNewsTime = 0;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit() {
    // Check for upcoming high-impact events
    CheckUpcomingEvents();

    return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick() {
    // Check if trading is allowed
    if(!CheckNewsFilter()) {
        if(m_tradingAllowed) {
            Print("Trading paused due to upcoming high-impact event");
            m_tradingAllowed = false;
        }
        return;
    }

    m_tradingAllowed = true;

    // Your trading logic here
    // ...
}

//+------------------------------------------------------------------+
//| Check for upcoming high-impact events                           |
//+------------------------------------------------------------------+
void CheckUpcomingEvents() {
    MqlCalendarValue values[];
    int count = CalendarValueNext(values, 24 * 3600);  // Next 24 hours

    for(int i = 0; i < count; i++) {
        if(values[i].importance == CALENDAR_IMPORTANCE_HIGH) {
            datetime eventTime = values[i].time;
            datetime currentTime = TimeCurrent();
            long minutesToEvent = (long)((eventTime - currentTime) / 60);

            if(minutesToEvent >= 0 && minutesToEvent <= InpMinutesBeforeNews) {
                Print("High-impact event approaching: ", values[i].name);
                Print("  Time until event: ", minutesToEvent, " minutes");
                Print("  Trading will be paused");
            }
        }
    }
}

//+------------------------------------------------------------------+
//| Check news filter                                                |
//+------------------------------------------------------------------+
bool CheckNewsFilter() {
    MqlCalendarValue values[];
    int count = CalendarValueNext(values, 24 * 3600);

    datetime currentTime = TimeCurrent();

    for(int i = 0; i < count; i++) {
        if(values[i].importance == CALENDAR_IMPORTANCE_HIGH) {
            long minutesToEvent = (long)((values[i].time - currentTime) / 60);
            long minutesSinceEvent = (long)((currentTime - values[i].time) / 60);

            // Check if we're in the exclusion window
            if((minutesToEvent >= 0 && minutesToEvent <= InpMinutesBeforeNews) ||
               (minutesSinceEvent >= 0 && minutesSinceEvent <= InpMinutesAfterNews)) {
                return false;  // Trading not allowed
            }
        }
    }

    return true;  // Trading allowed
}

//+------------------------------------------------------------------+
//| Timer function (check every minute)                             |
//+------------------------------------------------------------------+
void OnTimer() {
    CheckUpcomingEvents();
}
```

### Example 4: Historical Analysis

```mql5
//+------------------------------------------------------------------+
//| Analyze historical economic data                                |
//+------------------------------------------------------------------+
void AnalyzeHistoricalData(string countryCode, ulong eventId) {
    MqlCalendarValue values[];

    // Get data for past year
    datetime from = TimeCurrent() - PeriodSeconds(PERIOD_D1) * 365;
    datetime to = TimeCurrent();

    int count = CalendarValueHistory(values, from, to, countryCode, eventId);

    if(count == 0) {
        Print("No data found");
        return;
    }

    // Calculate statistics
    double totalActual = 0, totalForecast = 0;
    int surpriseCount = 0;

    Print("\n=== ECONOMIC DATA ANALYSIS ===");
    Print("Event ID: ", eventId);
    Print("Country: ", countryCode);
    Print("Data points: ", count);

    for(int i = 0; i < count; i++) {
        Print(TimeToString(values[i].time, TIME_DATE),
              " | Actual: ", values[i].actual,
              " | Forecast: ", values[i].forecast);

        totalActual += values[i].actual;
        totalForecast += values[i].forecast;

        // Count surprises (deviation > 10%)
        if(values[i].forecast != 0) {
            double deviation = MathAbs(values[i].actual - values[i].forecast) /
                             MathAbs(values[i].forecast) * 100;
            if(deviation > 10) {
                surpriseCount++;
            }
        }
    }

    double avgActual = totalActual / count;
    double avgForecast = totalForecast / count;

    Print("\n=== STATISTICS ===");
    Print("Average Actual: ", DoubleToString(avgActual, 2));
    Print("Average Forecast: ", DoubleToString(avgForecast, 2));
    Print("Surprise Events (>10% deviation): ", surpriseCount, " (",
          DoubleToString(surpriseCount * 100.0 / count, 1), "%)");
}
```

## Best Practices

### 1. Cache Data When Possible
Calendar data doesn't change frequently:

```mql5
// Cache events and refresh only periodically
static datetime lastCacheUpdate = 0;
static MqlCalendarValue cachedValues[];

if(TimeCurrent() - lastCacheUpdate > 3600) {  // Refresh every hour
    ArrayFree(cachedValues);
    CalendarValueNext(cachedValues, 7 * 24 * 3600);
    lastCacheUpdate = TimeCurrent();
}
```

### 2. Filter by Importance
Focus on high-impact events for trading decisions:

```mql5
if(values[i].importance == CALENDAR_IMPORTANCE_HIGH) {
    // Process high-impact event
}
```

### 3. Handle Time Zones
Be aware of time zone differences:

```mql5
// Convert to UTC if needed
datetime utcTime = values[i].time - TimeOffset();
```

### 4. Validate Data
Check for valid values:

```mql5
if(values[i].actual != 0 || values[i].forecast != 0) {
    // Data is valid
}
```

### 5. Error Handling
Always check return values:

```mql5
int count = CalendarValueHistory(values, from, to, "US");
if(count <= 0) {
    Print("No calendar data found");
    return;
}
```

## Event ID Reference

Common high-impact event IDs (may vary):
- **840015**: Non-Farm Payrolls (US)
- **840001**: Interest Rate Decision (FOMC)
- **840025**: Consumer Price Index (CPI)
- **840006**: Gross Domestic Product (GDP)
- **840013**: Retail Sales

Note: Event IDs can change. Use `CalendarEventByIndex()` to discover available events.

## See Also

- [Trading Functions](trading_functions.md) - Trade execution
- [Expert Advisor Development](expert.md) - EA patterns
- [MQL5 Economic Calendar Documentation](https://www.mql5.com/en/docs/economic_calendar)
