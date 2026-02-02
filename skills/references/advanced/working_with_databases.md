# Working with Databases in MQL5

MQL5 provides limited database capabilities primarily through file operations. For advanced database features, you typically need to use external DLLs or SQLite integration.

## Overview

MQL5 database options:
- **CSV files** - For simple tabular data
- **Binary files** - For structured data storage
- **SQLite** - Through built-in support (MQL5 build 2435+)
- **External databases** - Via DLL (MySQL, PostgreSQL, etc.)

## CSV Files (Simple Database)

### Writing to CSV

```mql5
void WriteTradeToCSV(ulong ticket, string symbol, double volume, double price) {
    int handle = FileOpen("trades.csv", FILE_READ|FILE_WRITE|FILE_CSV|FILE_ANSI, ",");

    if(handle != INVALID_HANDLE) {
        // Move to end
        FileSeek(handle, 0, SEEK_END);

        // Write header if file is empty
        if(FileSize(handle) == 0) {
            FileWrite(handle, "Time", "Ticket", "Symbol", "Volume", "Price");
        }

        // Write data
        FileWrite(handle, TimeToString(TimeCurrent()), ticket, symbol, volume, price);
        FileClose(handle);
    }
}
```

### Reading from CSV

```mql5
void ReadTradesFromCSV() {
    int handle = FileOpen("trades.csv", FILE_READ|FILE_CSV|FILE_ANSI, ",");

    if(handle != INVALID_HANDLE) {
        // Skip header
        FileReadString(handle);

        // Read data
        while(!FileIsEnding(handle)) {
            datetime time = StringToTime(FileReadString(handle));
            ulong ticket = (ulong)StringToInteger(FileReadString(handle));
            string symbol = FileReadString(handle);
            double volume = StringToDouble(FileReadString(handle));
            double price = StringToDouble(FileReadString(handle));

            Print(time, " - ", ticket, " - ", symbol, " - ", volume, " @ ", price);
        }

        FileClose(handle);
    }
}
```

## Binary Files (Structured Data)

### Writing Structures

```mql5
struct TradeRecord {
    datetime time;
    ulong     ticket;
    string    symbol;
    double    volume;
    double    openPrice;
    double    closePrice;
    double    profit;
};

void WriteTradeRecord(TradeRecord &record) {
    int handle = FileOpen("trades.bin", FILE_READ|FILE_WRITE|FILE_BIN);

    if(handle != INVALID_HANDLE) {
        FileSeek(handle, 0, SEEK_END);
        FileWriteStruct(handle, record);
        FileClose(handle);
    }
}
```

### Reading Structures

```mql5
void ReadAllTradeRecords() {
    int handle = FileOpen("trades.bin", FILE_READ|FILE_BIN);

    if(handle != INVALID_HANDLE) {
        TradeRecord record;

        while(!FileIsEnding(handle)) {
            if(FileReadStruct(handle, record) > 0) {
                Print("Trade: ", record.ticket, " ", record.symbol,
                      " Profit: ", record.profit);
            }
        }

        FileClose(handle);
    }
}
```

## SQLite Integration

MQL5 build 2435+ includes built-in SQLite support.

### Database Connection

```mql5
#include <Database/Database.mqh>

// Note: Actual SQLite functions use built-in MQL5 SQLite functions
int OnInit() {
    // Open database
    int db = DatabaseOpen("trading.db", DATABASE_OPEN_READWRITE | DATABASE_OPEN_CREATE);

    if(db == 0) {
        Print("Failed to open database");
        return INIT_FAILED;
    }

    // Create table
    string query = "CREATE TABLE IF NOT EXISTS trades ("
                   "id INTEGER PRIMARY KEY AUTOINCREMENT, "
                   "time INTEGER, "
                   "symbol TEXT, "
                   "volume REAL, "
                   "price REAL, "
                   "profit REAL)";

    if(!DatabaseExecute(db, query)) {
        Print("Failed to create table: ", DatabaseError(db));
        DatabaseClose(db);
        return INIT_FAILED;
    }

    Print("Database initialized successfully");
    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) {
    int db = DatabaseOpen("trading.db", DATABASE_OPEN_READWRITE);
    if(db != 0) {
        DatabaseClose(db);
    }
}
```

### Insert Data

```mql5
void InsertTrade(string symbol, double volume, double price) {
    int db = DatabaseOpen("trading.db", DATABASE_OPEN_READWRITE);

    if(db != 0) {
        // Prepare statement
        int stmt = DatabasePrepare(db, "INSERT INTO trades (time, symbol, volume, price) VALUES (?, ?, ?, ?)");

        if(stmt != 0) {
            // Bind parameters
            DatabaseBind(stmt, 0, (long)TimeCurrent());
            DatabaseBind(stmt, 1, symbol);
            DatabaseBind(stmt, 2, volume);
            DatabaseBind(stmt, 3, price);

            // Execute
            if(!DatabaseRead(stmt)) {
                Print("Failed to insert: ", DatabaseError(db));
            }

            DatabaseFinalize(stmt);
        }

        DatabaseClose(db);
    }
}
```

### Query Data

```mql5
void QueryTrades() {
    int db = DatabaseOpen("trading.db", DATABASE_OPEN_READONLY);

    if(db != 0) {
        int stmt = DatabasePrepare(db, "SELECT * FROM trades ORDER BY time DESC LIMIT 10");

        if(stmt != 0) {
            // Read results
            for(int i = 0; DatabaseRead(stmt); i++) {
                long time = DatabaseColumnInt(stmt, 1);
                string symbol = DatabaseColumnText(stmt, 2);
                double volume = DatabaseColumnDouble(stmt, 3);
                double price = DatabaseColumnDouble(stmt, 4);

                Print(TimeToString(time), " | ", symbol, " | ", volume, " | ", price);
            }

            DatabaseFinalize(stmt);
        }

        DatabaseClose(db);
    }
}
```

## Data Management Patterns

### Logger Class

```mql5
class CLogger {
private:
    string m_filename;

public:
    CLogger(string filename) : m_filename(filename) {}

    void Log(string message) {
        int handle = FileOpen(m_filename, FILE_READ|FILE_WRITE|FILE_TXT|FILE_ANSI);

        if(handle != INVALID_HANDLE) {
            FileSeek(handle, 0, SEEK_END);
            string logEntry = TimeToString(TimeCurrent()) + " | " + message + "\n";
            FileWriteString(handle, logEntry);
            FileClose(handle);
        }
    }

    void LogTrade(ulong ticket, string symbol, double volume, double price) {
        string msg = "TRADE | Ticket: " + IntegerToString(ticket) +
                    " | Symbol: " + symbol +
                    " | Volume: " + DoubleToString(volume, 2) +
                    " | Price: " + DoubleToString(price, 5);
        Log(msg);
    }
};

// Usage
CLogger *logger;

int OnInit() {
    logger = new CLogger("trading_log.txt");
    logger.Log("Expert Advisor started");
    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) {
    logger.Log("Expert Advisor stopped");
    delete logger;
}
```

### Settings Manager

```mql5
class CSettingsManager {
private:
    string m_filename;

public:
    CSettingsManager(string filename) : m_filename(filename) {}

    bool SaveSetting(string key, string value) {
        int handle = FileOpen(m_filename, FILE_READ|FILE_WRITE|FILE_CSV|FILE_ANSI, "=");

        if(handle == INVALID_HANDLE) return false;

        // Check if key exists
        bool found = false;
        FileSeek(handle, 0, SEEK_SET);

        while(!FileIsEnding(handle)) {
            string k = FileReadString(handle);
            if(k == key) {
                // Update value
                FileWrite(handle, key, value);
                found = true;
                break;
            }
            FileReadString(handle);  // Skip value
        }

        if(!found) {
            FileSeek(handle, 0, SEEK_END);
            FileWrite(handle, key, value);
        }

        FileClose(handle);
        return true;
    }

    string LoadSetting(string key, string defaultValue = "") {
        int handle = FileOpen(m_filename, FILE_READ|FILE_CSV|FILE_ANSI, "=");

        if(handle == INVALID_HANDLE) return defaultValue;

        while(!FileIsEnding(handle)) {
            string k = FileReadString(handle);
            string v = FileReadString(handle);
            if(k == key) {
                FileClose(handle);
                return v;
            }
        }

        FileClose(handle);
        return defaultValue;
    }
};
```

## Performance Tips

1. **Batch writes**: Collect data and write periodically
2. **Use binary files**: Faster than CSV for large datasets
3. **Index files**: Keep separate index for fast lookups
4. **Compress data**: Use compact formats
5. **Async writes**: Consider separate file write timer

## Complete Example: Trade History Manager

```mql5
//+------------------------------------------------------------------+
//| Trade History Manager                                            |
//+------------------------------------------------------------------+
class CTradeHistory {
private:
    string m_fileBin;
    string m_fileCSV;

public:
    CTradeHistory(string baseName) {
        m_fileBin = baseName + ".bin";
        m_fileCSV = baseName + ".csv";
    }

    void SaveTrade(ulong ticket, string symbol, double volume, double price, double profit) {
        // Save to binary
        SaveTradeBinary(ticket, symbol, volume, price, profit);

        // Save to CSV
        SaveTradeCSV(ticket, symbol, volume, price, profit);
    }

private:
    void SaveTradeBinary(ulong ticket, string symbol, double volume, double price, double profit) {
        struct TradeData {
            datetime time;
            ulong     ticket;
            char      symbol[10];
            double    volume;
            double    price;
            double    profit;
        };

        TradeData data;
        data.time = TimeCurrent();
        data.ticket = ticket;
        StringToCharArray(symbol, data.symbol, 0, 9);
        data.volume = volume;
        data.price = price;
        data.profit = profit;

        int handle = FileOpen(m_fileBin, FILE_READ|FILE_WRITE|FILE_BIN);
        if(handle != INVALID_HANDLE) {
            FileSeek(handle, 0, SEEK_END);
            FileWriteStruct(handle, data);
            FileClose(handle);
        }
    }

    void SaveTradeCSV(ulong ticket, string symbol, double volume, double price, double profit) {
        int handle = FileOpen(m_fileCSV, FILE_READ|FILE_WRITE|FILE_CSV|FILE_ANSI, ",");

        if(handle != INVALID_HANDLE) {
            FileSeek(handle, 0, SEEK_END);

            if(FileSize(handle) == 0) {
                FileWrite(handle, "Time,Ticket,Symbol,Volume,Price,Profit");
            }

            FileWrite(handle, TimeToString(TimeCurrent()), ticket, symbol, volume, price, profit);
            FileClose(handle);
        }
    }
};

// Usage
CTradeHistory *tradeHistory;

int OnInit() {
    tradeHistory = new CTradeHistory("trade_history");
    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) {
    delete tradeHistory;
}

void OnTrade() {
    // Check for new trade
    for(int i = PositionsTotal() - 1; i >= 0; i--) {
        if(PositionSelectByTicket(PositionGetTicket(i))) {
            ulong ticket = PositionGetInteger(POSITION_TICKET);
            string symbol = PositionGetString(POSITION_SYMBOL);
            double volume = PositionGetDouble(POSITION_VOLUME);
            double price = PositionGetDouble(POSITION_PRICE_OPEN);

            // Save trade
            tradeHistory->SaveTrade(ticket, symbol, volume, price, 0);
        }
    }
}
```

## See Also

- [File Operations](files.md) - File I/O reference
- [Standard Library](https://www.mql5.com/en/docs/standard_library) - Built-in classes
- [SQLite Documentation](https://www.mql5.com/en/articles/592) - SQLite integration guide
