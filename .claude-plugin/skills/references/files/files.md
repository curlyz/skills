# File Functions Reference

Complete reference for file I/O operations in MQL5. File operations are strictly controlled for security and can only be performed within the "file sandbox".

## Table of Contents

- [File Sandbox Security](#file-sandbox-security)
- [File Open Modes and Flags](#file-open-modes-and-flags)
- [Core File Operations](#core-file-operations)
- [File Reading Functions](#file-reading-functions)
- [File Writing Functions](#file-writing-functions)
- [Binary File Operations](#binary-file-operations)
- [CSV File Operations](#csv-file-operations)
- [File Management](#file-management)
- [Folder Operations](#folder-operations)
- [File Search Functions](#file-search-functions)

---

## File Sandbox Security

For security reasons, MQL5 file operations are restricted to specific directories:

### Allowed Directories

1. **Terminal Data Folder**
   - Path: `terminal_data_folder\MQL5\FILES\`
   - Access via: `TerminalInfoString(TERMINAL_DATA_PATH)`
   - View: Menu → File → Open Data Directory

2. **Common Folder** (shared across all terminals)
   - Path: `C:\Documents and Settings\All Users\Application Data\MetaQuotes\Terminal\Common\Files`
   - Access via: `TerminalInfoString(TERMINAL_COMMONDATA_PATH)`

### Important Notes

- Work with files from other directories is **prohibited**
- Subfolders are automatically created when opening files for writing
- Use `FILE_COMMON` flag to access the common folder

```mql5
// Get folder paths programmatically
string terminal_data_path = TerminalInfoString(TERMINAL_DATA_PATH);
string common_data_path = TerminalInfoString(TERMINAL_COMMONDATA_PATH);

// Correct file opening (relative path)
int handle = FileOpen("data.csv", FILE_WRITE|FILE_CSV);

// INCORRECT - absolute paths don't work in sandbox
int handle = FileOpen("C:\\folder\\data.csv", FILE_WRITE|FILE_CSV); // FAILS
```

---

## File Open Modes and Flags

### Basic Mode Flags

| Flag | Description |
|------|-------------|
| `FILE_READ` | Open file for reading |
| `FILE_WRITE` | Open file for writing |
| `FILE_BIN` | Binary mode (no string conversion) |
| `FILE_CSV` | CSV format (items converted to strings, separated by delimiter) |
| `FILE_TXT` | Text file (same as CSV, but delimiter ignored) |

### Encoding Flags

| Flag | Description |
|------|-------------|
| `FILE_ANSI` | ANSI encoding (single-byte characters) |
| `FILE_UNICODE` | Unicode encoding (double-byte characters) |
| `CP_ACP` | ANSI code page (default) |
| `CP_UTF7` | UTF-7 code page |
| `CP_UTF8` | UTF-8 code page |

### Sharing Flags

| Flag | Description |
|------|-------------|
| `FILE_SHARE_READ` | Allow shared reading from multiple programs |
| `FILE_SHARE_WRITE` | Allow shared writing from multiple programs |

### Location Flags

| Flag | Description |
|------|-------------|
| `FILE_COMMON` | File located in common folder for all terminals |

### Combining Flags

Use bitwise OR (`|`) to combine flags:

```mql5
// Open CSV file for reading and writing
int handle = FileOpen("data.csv", FILE_READ|FILE_WRITE|FILE_CSV);

// Open binary file for writing in common folder
int handle = FileOpen("data.bin", FILE_WRITE|FILE_BIN|FILE_COMMON);

// Open Unicode text file for writing with custom delimiter
int handle = FileOpen("data.txt", FILE_WRITE|FILE_TXT|FILE_UNICODE, ';');
```

---

## Core File Operations

### FileOpen

Opens a file with specified name and flags.

```mql5
int FileOpen(
    string  file_name,      // File name (can include subfolders)
    int     open_flags,     // Combination of flags
    short   delimiter='\t', // CSV/TXT delimiter (default: tab)
    uint    codepage=CP_ACP // Code page
    );
```

**Parameters:**
- `file_name`: File name, can contain subfolders (auto-created if writing)
- `open_flags`: Combination of operation mode flags
- `delimiter`: Separator for CSV/TXT files (0 = no separator)
- `codepage`: Code page constant (default: system ANSI)

**Return Value:**
- File handle (int) on success
- `INVALID_HANDLE` on failure

**Examples:**

```mql5
// Example 1: Create CSV file with default tab delimiter
int handle = FileOpen("fractals.csv", FILE_WRITE|FILE_CSV);
if (handle != INVALID_HANDLE) {
    FileWrite(handle, TimeCurrent(), Symbol(), EnumToString(_Period));
    FileClose(handle);
}

// Example 2: Open binary file in subfolder
int handle = FileOpen("Research/data.bin", FILE_READ|FILE_BIN);

// Example 3: Create text file with semicolon delimiter
int handle = FileOpen("prices.txt", FILE_WRITE|FILE_TXT|FILE_ANSI, ';');
```

### FileClose

Closes a previously opened file.

```mql5
void FileClose(int file_handle);
```

**Example:**

```mql5
int handle = FileOpen("data.csv", FILE_WRITE|FILE_CSV);
if (handle != INVALID_HANDLE) {
    FileWrite(handle, "Data");
    FileClose(handle);  // Always close files when done
}
```

### FileIsExist

Checks if a file exists.

```mql5
bool FileIsExist(
    const string file_name,
    int common_flag = 0  // FILE_COMMON for common folder
    );
```

**Return Value:**
- `true` if file exists
- `false` if file doesn't exist

**Example:**

```mql5
if (FileIsExist("data.csv")) {
    Print("File exists!");
} else {
    Print("File not found");
}
```

### FileDelete

Deletes a specified file.

```mql5
bool FileDelete(
    const string file_name,
    int common_flag = 0  // FILE_COMMON for common folder
    );
```

**Example:**

```mql5
if (FileDelete("old_data.csv")) {
    Print("File deleted successfully");
} else {
    Print("Failed to delete file, error: ", GetLastError());
}
```

### FileCopy

Copies a file to another location.

```mql5
bool FileCopy(
    const string src_file_name,
    int         src_common_flag,
    const string dst_file_name,
    int         dst_common_flag,
    int         mode_flags
    );
```

**Example:**

```mql5
// Copy from local to common folder
bool success = FileCopy(
    "data.csv",           // Source
    0,                    // Local folder
    "backup/data.csv",    // Destination
    FILE_COMMON,          // Common folder
    FILE_REWRITE          // Overwrite if exists
    );
```

### FileMove

Moves or renames a file.

```mql5
bool FileMove(
    const string src_file_name,
    int         src_common_flag,
    const string dst_file_name,
    int         dst_common_flag,
    int         mode_flags
    );
```

**Example:**

```mql5
// Rename file
bool success = FileMove(
    "old_name.csv",
    0,
    "new_name.csv",
    0,
    0
    );
```

---

## File Reading Functions

### FileReadString

Reads a string from the current file position.

```mql5
string FileReadString(
    int file_handle,
    int length = 0  // Number of characters (0 = until delimiter)
    );
```

**Examples:**

```mql5
// Read until delimiter (CSV/TXT)
int handle = FileOpen("data.csv", FILE_READ|FILE_CSV);
string value = FileReadString(handle);

// Read specific number of characters (BIN)
string data = FileReadString(handle, 100);
```

### FileReadNumber

Reads a numeric value from CSV file.

```mql5
double FileReadNumber(int file_handle);
```

**Example:**

```mql5
int handle = FileOpen("prices.csv", FILE_READ|FILE_CSV);
if (handle != INVALID_HANDLE) {
    double price = FileReadNumber(handle);
    Print("Price: ", price);
    FileClose(handle);
}
```

### FileReadInteger

Reads an integer value from binary file.

```mql5
int FileReadInteger(
    int file_handle,
    int size = sizeof(int)  // Size in bytes (1, 2, or 4)
    );
```

**Example:**

```mql5
int handle = FileOpen("data.bin", FILE_READ|FILE_BIN);
int value = FileReadInteger(handle);
```

### FileReadDouble / FileReadFloat

Reads floating-point values from binary file.

```mql5
double FileReadDouble(int file_handle);
float FileReadFloat(int file_handle);
```

### FileReadBool

Reads a boolean value from CSV file.

```mql5
bool FileReadBool(int file_handle);
```

### FileReadDatetime

Reads a datetime value from CSV file.

Supported formats:
- `YYYY.MM.DD HH:MM:SS`
- `YYYY.MM.DD`
- `HH:MM:SS`

```mql5
datetime FileReadDatetime(int file_handle);
```

### FileReadArray

Reads arrays (except strings) from binary file.

```mql5
uint FileReadArray(
    int    file_handle,
    void&  array[],      // Target array
    int    start = 0,    // Start position
    int    count = WHOLE_ARRAY  // Number of elements
    );
```

**Example:**

```mql5
// Structure for data
struct PriceData {
    datetime date;
    double   bid;
    double   ask;
};

PriceData arr[];
int handle = FileOpen("data.bin", FILE_READ|FILE_BIN);

if (handle != INVALID_HANDLE) {
    // Read all data
    FileReadArray(handle, arr);

    // Read first 10 elements
    FileReadArray(handle, arr, 0, 10);

    FileClose(handle);
}
```

### FileReadStruct

Reads structure from binary file.

```mql5
uint FileReadStruct(
    int   file_handle,
    void& struct_var  // Structure variable
    );
```

**Example:**

```mql5
struct TradeInfo {
    datetime time;
    double   price;
    int      volume;
};

TradeInfo trade;
int handle = FileOpen("trades.bin", FILE_READ|FILE_BIN);

if (handle != INVALID_HANDLE) {
    FileReadStruct(handle, trade);
    Print("Time: ", trade.time, " Price: ", trade.price);
    FileClose(handle);
}
```

---

## File Writing Functions

### FileWrite

Writes data to CSV or TXT file.

```mql5
uint FileWrite(
    int file_handle,
    ...  // Up to 63 parameters of any type
    );
```

**Note:** Automatically inserts delimiter between values and adds line end `\r\n`.

**Examples:**

```mql5
int handle = FileOpen("data.csv", FILE_WRITE|FILE_CSV);

// Write multiple values
FileWrite(handle, TimeCurrent(), Symbol(), Bid, Ask);

// Write mixed types
FileWrite(handle, "Date", "Time", "Price", "Volume");
FileWrite(handle, Date, Time, Price, Volume);

FileClose(handle);
```

### FileWriteString

Writes string value to file.

```mql5
uint FileWriteString(
    int    file_handle,
    string str,
    int    size = -1  // String length (-1 = entire string)
    );
```

### FileWriteInteger

Writes integer value to binary file.

```mql5
uint FileWriteInteger(
    int file_handle,
    int value,
    int size = sizeof(int)  // Size in bytes
    );
```

### FileWriteDouble / FileWriteFloat

Writes floating-point values to binary file.

```mql5
uint FileWriteDouble(int file_handle, double value);
uint FileWriteFloat(int file_handle, float value);
```

### FileWriteLong

Writes long value to binary file.

```mql5
uint FileWriteLong(int file_handle, long value);
```

### FileWriteArray

Writes array to binary file.

```mql5
uint FileWriteArray(
    int         file_handle,
    const void& array[],
    int         start = 0,
    int         count = WHOLE_ARRAY
    );
```

**Example:**

```mql5
struct PriceData {
    datetime date;
    double   bid;
    double   ask;
};

PriceData arr[20];
// ... fill array ...

int handle = FileOpen("data.bin", FILE_WRITE|FILE_BIN);

if (handle != INVALID_HANDLE) {
    // Write entire array
    FileWriteArray(handle, arr);

    // Write first 10 elements
    FileWriteArray(handle, arr, 0, 10);

    FileClose(handle);
}
```

### FileWriteStruct

Writes structure to binary file.

```mql5
uint FileWriteStruct(
    int         file_handle,
    const void& struct_var
    );
```

**Example:**

```mql5
struct TradeInfo {
    datetime time;
    double   price;
    int      volume;
};

TradeInfo trade;
trade.time = TimeCurrent();
trade.price = SymbolInfoDouble(Symbol(), SYMBOL_BID);
trade.volume = 100;

int handle = FileOpen("trades.bin", FILE_WRITE|FILE_BIN);

if (handle != INVALID_HANDLE) {
    FileWriteStruct(handle, trade);
    FileClose(handle);
}
```

---

## Binary File Operations

### FileSize

Returns file size in bytes.

```mql5
long FileSize(int file_handle);
```

### FileTell

Returns current position of file pointer.

```mql5
long FileTell(int file_handle);
```

### FileSeek

Moves file pointer to specified position.

```mql5
bool FileSeek(
    long file_handle,
    long offset,        // Offset in bytes
    ENUM_FILE_POSITION origin  // Reference position
    );
```

**Origin Values:**
- `SEEK_CUR` - Current position
- `SEEK_SET` - Beginning of file
- `SEEK_END` - End of file

**Example:**

```mql5
int handle = FileOpen("data.bin", FILE_READ|FILE_BIN);

// Move to beginning
FileSeek(handle, 0, SEEK_SET);

// Move to end (for appending)
FileSeek(handle, 0, SEEK_END);

// Move 10 bytes forward from current position
FileSeek(handle, 10, SEEK_CUR);
```

### FileIsEnding

Checks if end of file reached.

```mql5
bool FileIsEnding(int file_handle);
```

### FileIsLineEnding

Checks if end of line reached (text files).

```mql5
bool FileIsLineEnding(int file_handle);
```

### FileFlush

Writes buffered data to disk.

```mql5
void FileFlush(int file_handle);
```

**Use when:** You need to ensure data is written immediately without closing the file.

### FileGetInteger

Gets integer file property.

```mql5
long FileGetInteger(
    int                   file_handle,
    ENUM_FILE_PROPERTY    property_id,
    bool                  common_flag = false
    );
```

**Properties:**
- `FILE_EXISTS` - File exists
- `FILE_CREATE_DATE` - Creation date
- `FILE_MODIFY_DATE` - Modification date
- `FILE_SIZE` - File size

**Example:**

```mql5
long size = FileGetInteger(handle, FILE_SIZE);
datetime modified = (datetime)FileGetInteger(handle, FILE_MODIFY_DATE);
```

---

## CSV File Operations

### Reading CSV Files

```mql5
// Open CSV file with semicolon delimiter
int handle = FileOpen("data.csv", FILE_READ|FILE_CSV|FILE_ANSI, ';');

if (handle != INVALID_HANDLE) {
    // Read until end of file
    while (!FileIsEnding(handle)) {
        string col1 = FileReadString(handle);
        string col2 = FileReadString(handle);
        double col3 = FileReadNumber(handle);

        Print(col1, " ", col2, " ", col3);

        // Skip to next line
        FileIsLineEnding(handle);
    }

    FileClose(handle);
}
```

### Writing CSV Files

```mql5
// Write CSV with custom delimiter
int handle = FileOpen("output.csv", FILE_WRITE|FILE_CSV|FILE_ANSI, ',');

if (handle != INVALID_HANDLE) {
    // Write header
    FileWrite(handle, "Date", "Symbol", "Bid", "Ask");

    // Write data
    FileWrite(handle, TimeCurrent(), Symbol(), Bid, Ask);

    FileClose(handle);
}
```

---

## File Management

### FileSelectDialog

Opens file/folder selection dialog.

```mql5
string FileSelectDialog(
    long   hwnd,
    string title,
    string init_dir,
    string filter,
    uint   flags,
    string& filename,
    bool   selection_mode = false
    );
```

### FileLoad

Reads entire binary file into array.

```mql5
uint FileLoad(
    const string file_name,
    void&        array[],
    int          common_flag = 0
    );
```

### FileSave

Writes entire array to binary file.

```mql5
bool FileSave(
    const string file_name,
    const void&  array[],
    int          common_flag = 0
    );
```

**Examples:**

```mql5
// Save array to file
double prices[10];
// ... fill array ...
FileSave("prices.bin", prices);

// Load array from file
double loaded_prices[];
FileLoad("prices.bin", loaded_prices);
```

---

## Folder Operations

### FolderCreate

Creates a folder in Files directory.

```mql5
bool FolderCreate(
    const string folder_name,
    int          common_flag = 0
    );
```

**Example:**

```mql5
if (FolderCreate("MyData/Archive")) {
    Print("Folder created");
}

// Create subfolder when opening file
int handle = FileOpen("Research/data.csv", FILE_WRITE|FILE_CSV);
// "Research" folder created automatically
```

### FolderDelete

Deletes empty folder.

```mql5
bool FolderDelete(
    const string folder_name,
    int          common_flag = 0
    );
```

**Note:** Folder must be empty to delete.

### FolderClean

Deletes all files in specified folder.

```mql5
bool FolderClean(
    const string folder_name,
    int          common_flag = 0
    );
```

---

## File Search Functions

### FileFindFirst

Begins file search in directory.

```mql5
long FileFindFirst(
    const string filter,
    string&      found_filename,
    int          common_flag = 0
    );
```

**Returns:** Search handle or `INVALID_HANDLE`

### FileFindNext

Continues file search.

```mql5
bool FileFindNext(
    long   search_handle,
    string& returned_filename
    );
```

### FileFindClose

Closes search handle.

```mql5
void FileFindClose(long search_handle);
```

**Example:**

```mql5
string filename;
long handle = FileFindFirst("*.csv", filename);

if (handle != INVALID_HANDLE) {
    do {
        Print("Found file: ", filename);
    } while (FileFindNext(handle, filename));

    FileFindClose(handle);
}
```

---

## Complete Examples

### Example 1: Log Prices to CSV

```mql5
//+------------------------------------------------------------------+
//| Write price data to CSV file                                     |
//+------------------------------------------------------------------+
void WritePricesToCSV() {
    string filename = "prices.csv";
    int handle = FileOpen(filename, FILE_WRITE|FILE_CSV|FILE_ANSI, ',');

    if (handle != INVALID_HANDLE) {
        // Write header
        FileWrite(handle, "DateTime", "Symbol", "Bid", "Ask");

        // Write current data
        FileWrite(handle, TimeCurrent(), Symbol(), Bid, Ask);

        FileClose(handle);
        Print("Data written to ", filename);
    } else {
        Print("Failed to open file, error: ", GetLastError());
    }
}
```

### Example 2: Read Configuration from CSV

```mql5
//+------------------------------------------------------------------+
//| Read settings from CSV configuration file                        |
//+------------------------------------------------------------------+
void LoadSettings() {
    string filename = "config.csv";
    int handle = FileOpen(filename, FILE_READ|FILE_CSV|FILE_ANSI, '=');

    if (handle != INVALID_HANDLE) {
        while (!FileIsEnding(handle)) {
            string key = FileReadString(handle);
            string value = FileReadString(handle);

            if (key == "TakeProfit") {
                double tp = StringToDouble(value);
                Print("TakeProfit = ", tp);
            } else if (key == "StopLoss") {
                double sl = StringToDouble(value);
                Print("StopLoss = ", sl);
            }

            // Move to next line
            while (!FileIsLineEnding(handle) && !FileIsEnding(handle)) {
                FileReadString(handle);
            }
        }

        FileClose(handle);
    } else {
        Print("Config file not found");
    }
}
```

### Example 3: Binary Data Storage

```mql5
//+------------------------------------------------------------------+
//| Store trade data in binary format                                |
//+------------------------------------------------------------------+
struct TradeRecord {
    datetime time;
    double   price;
    int      volume;
};

void SaveTradeData() {
    TradeRecord records[];
    ArrayResize(records, 100);

    // Fill array with data
    for (int i = 0; i < 100; i++) {
        records[i].time = TimeCurrent() - i * PeriodSeconds();
        records[i].price = SymbolInfoDouble(Symbol(), SYMBOL_BID);
        records[i].volume = i * 10;
    }

    // Save to binary file
    int handle = FileOpen("trades.bin", FILE_WRITE|FILE_BIN);

    if (handle != INVALID_HANDLE) {
        FileWriteArray(handle, records);
        FileClose(handle);
        Print("Trade data saved");
    }
}

void LoadTradeData() {
    TradeRecord records[];
    int handle = FileOpen("trades.bin", FILE_READ|FILE_BIN);

    if (handle != INVALID_HANDLE) {
        FileReadArray(handle, records);
        FileClose(handle);

        Print("Loaded ", ArraySize(records), " records");

        // Display first record
        if (ArraySize(records) > 0) {
            Print("Time: ", records[0].time);
            Print("Price: ", records[0].price);
            Print("Volume: ", records[0].volume);
        }
    }
}
```

### Example 4: File Management Utility

```mql5
//+------------------------------------------------------------------+
//| Clean up old files                                               |
//+------------------------------------------------------------------+
void CleanOldFiles(datetime cutoffDate) {
    string filename;
    long handle = FileFindFirst("*.csv", filename);

    if (handle != INVALID_HANDLE) {
        do {
            datetime fileDate = (datetime)FileGetInteger(
                filename,
                FILE_CREATE_DATE,
                false
            );

            if (fileDate < cutoffDate) {
                if (FileDelete(filename)) {
                    Print("Deleted old file: ", filename);
                }
            }
        } while (FileFindNext(handle, filename));

        FileFindClose(handle);
    }
}

// Usage: Delete files older than 30 days
void OnStart() {
    datetime cutoff = TimeCurrent() - 30 * 24 * 3600;
    CleanOldFiles(cutoff);
}
```

---

## Error Handling Best Practices

### 1. Always Check Return Values

```mql5
int handle = FileOpen("data.csv", FILE_WRITE|FILE_CSV);

if (handle == INVALID_HANDLE) {
    int error = GetLastError();
    Print("FileOpen failed, error: ", error);
    return;
}

// ... file operations ...

FileClose(handle);
```

### 2. Reset Last Error Before Operations

```mql5
ResetLastError();
int handle = FileOpen("data.csv", FILE_READ|FILE_BIN);

if (handle == INVALID_HANDLE) {
    Print("Error opening file: ", GetLastError());
}
```

### 3. Handle Named Pipes

```mql5
// Named pipe format: "\\servername\pipe\pipename"
// Local pipe: "\\.\pipe\pipename"

int handle = FileOpen("\\\\.\\pipe\\mypipe", FILE_READ|FILE_WRITE);

if (handle != INVALID_HANDLE) {
    // Use FileFlush and FileSeek between read/write operations
    FileFlush(handle);
    FileSeek(handle, 0, SEEK_SET);

    // ... pipe operations ...

    FileClose(handle);
}
```

---

## Quick Reference Summary

| Function | Purpose | Return Type |
|----------|---------|-------------|
| `FileOpen` | Open file | `int` (handle) |
| `FileClose` | Close file | `void` |
| `FileIsExist` | Check existence | `bool` |
| `FileDelete` | Delete file | `bool` |
| `FileCopy` | Copy file | `bool` |
| `FileMove` | Move/rename | `bool` |
| `FileReadString` | Read string | `string` |
| `FileReadNumber` | Read number | `double` |
| `FileReadArray` | Read array | `uint` |
| `FileReadStruct` | Read structure | `uint` |
| `FileWrite` | Write CSV/TXT | `uint` |
| `FileWriteArray` | Write array | `uint` |
| `FileWriteStruct` | Write structure | `uint` |
| `FileSeek` | Move pointer | `bool` |
| `FileTell` | Get position | `long` |
| `FileSize` | Get size | `long` |
| `FileIsEnding` | Check EOF | `bool` |
| `FileFlush` | Write buffer | `void` |
| `FileFindFirst` | Start search | `long` |
| `FileFindNext` | Continue search | `bool` |
| `FileFindClose` | End search | `void` |
| `FolderCreate` | Create folder | `bool` |
| `FolderDelete` | Delete folder | `bool` |
| `FolderClean` | Empty folder | `bool` |
