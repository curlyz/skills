# Error Codes and Constants

**Source:** https://www.mql5.com/en/docs/constants/errorswarnings
**Last Updated:** 2025-02-01
**Priority:** P3 (Enhancement)
**Category:** Constants

---

## Table of Contents

1. [Overview](#overview)
2. [Trade Server Return Codes](#trade-server-return-codes)
3. [Runtime Errors](#runtime-errors)
4. [Compiler Errors](#compiler-errors)
5. [Compiler Warnings](#compiler-warnings)
6. [Error Handling Best Practices](#error-handling-best-practices)
7. [Common Error Scenarios](#common-error-scenarios)
8. [See Also](#see-also)

---

## Overview

MQL5 provides several categories of error codes to help developers diagnose and handle issues in their trading programs:

- **Trade Server Return Codes** - Returned by trade operations (OrderSend, OrderSendAsync)
- **Runtime Errors** - Obtained via GetLastError() during program execution
- **Compilation Errors** - Errors that prevent successful compilation
- **Compiler Warnings** - Informational messages during compilation (non-blocking)

### Error Code Functions

```mql5
// Get the last error code
int errorCode = GetLastError();

// Reset the last error code to zero
ResetLastError();

// Get error description
string errorDesc = ErrorDescription(errorCode);
```

---

## Trade Server Return Codes

Trade server return codes are returned by the `retcode` field in the `MqlTradeResult` structure after executing trade operations using `OrderSend()` or `OrderSendAsync()`.

### Successful Operations (10000-10010)

| Code | Constant | Description |
|------|----------|-------------|
| 10004 | TRADE_RETCODE_REQUOTE | Requote |
| 10006 | TRADE_RETCODE_REJECT | Request rejected |
| 10007 | TRADE_RETCODE_CANCEL | Request canceled by trader |
| 10008 | TRADE_RETCODE_PLACED | Order placed |
| 10009 | TRADE_RETCODE_DONE | Request completed |
| 10010 | TRADE_RETCODE_DONE_PARTIAL | Only part of the request was completed |

### Error Codes (10011-10046)

| Code | Constant | Description |
|------|----------|-------------|
| 10011 | TRADE_RETCODE_ERROR | Request processing error |
| 10012 | TRADE_RETCODE_TIMEOUT | Request canceled by timeout |
| 10013 | TRADE_RETCODE_INVALID | Invalid request |
| 10014 | TRADE_RETCODE_INVALID_VOLUME | Invalid volume in the request |
| 10015 | TRADE_RETCODE_INVALID_PRICE | Invalid price in the request |
| 10016 | TRADE_RETCODE_INVALID_STOPS | Invalid stops in the request |
| 10017 | TRADE_RETCODE_TRADE_DISABLED | Trade is disabled |
| 10018 | TRADE_RETCODE_MARKET_CLOSED | Market is closed |
| 10019 | TRADE_RETCODE_NO_MONEY | There is not enough money to complete the request |
| 10020 | TRADE_RETCODE_PRICE_CHANGED | Prices changed |
| 10021 | TRADE_RETCODE_PRICE_OFF | There are no quotes to process the request |
| 10022 | TRADE_RETCODE_INVALID_EXPIRATION | Invalid order expiration date in the request |
| 10023 | TRADE_RETCODE_ORDER_CHANGED | Order state changed |
| 10024 | TRADE_RETCODE_TOO_MANY_REQUESTS | Too frequent requests |
| 10025 | TRADE_RETCODE_NO_CHANGES | No changes in request |
| 10026 | TRADE_RETCODE_SERVER_DISABLES_AT | Autotrading disabled by server |
| 10027 | TRADE_RETCODE_CLIENT_DISABLES_AT | Autotrading disabled by client terminal |
| 10028 | TRADE_RETCODE_LOCKED | Request locked for processing |
| 10029 | TRADE_RETCODE_FROZEN | Order or position frozen |
| 10030 | TRADE_RETCODE_INVALID_FILL | Invalid order filling type |
| 10031 | TRADE_RETCODE_CONNECTION | No connection with the trade server |
| 10032 | TRADE_RETCODE_ONLY_REAL | Operation is allowed only for live accounts |
| 10033 | TRADE_RETCODE_LIMIT_ORDERS | The number of pending orders has reached the limit |
| 10034 | TRADE_RETCODE_LIMIT_VOLUME | The volume of orders and positions for the symbol has reached the limit |
| 10035 | TRADE_RETCODE_INVALID_ORDER | Incorrect or prohibited order type |
| 10036 | TRADE_RETCODE_POSITION_CLOSED | Position with the specified POSITION_IDENTIFIER has already been closed |
| 10038 | TRADE_RETCODE_INVALID_CLOSE_VOLUME | A close volume exceeds the current position volume |
| 10039 | TRADE_RETCODE_CLOSE_ORDER_EXIST | A close order already exists for a specified position. This may happen when working in the hedging system:
  - When attempting to close a position with an opposite one, while close orders for the position already exist
  - When attempting to fully or partially close a position if the total volume of the already present close orders and the newly placed one exceeds the current position volume
| 10040 | TRADE_RETCODE_LIMIT_POSITIONS | The number of open positions simultaneously present on an account can be limited by the server settings. After a limit is reached, the server returns the TRADE_RETCODE_LIMIT_POSITIONS error when attempting to place an order. The limitation operates differently depending on the position accounting type:
  - **Netting** — number of open positions is considered. When a limit is reached, the platform does not let placing new orders whose execution may increase the number of open positions. In fact, the platform allows placing orders only for the symbols that already have open positions. The current pending orders are not considered since their execution may lead to changes in the current positions but it cannot increase their number.
  - **Hedging** — pending orders are considered together with open positions, since a pending order activation always leads to opening a new position. When a limit is reached, the platform does not allow placing both new market orders for opening positions and pending orders.
| 10041 | TRADE_RETCODE_REJECT_CANCEL | The pending order activation request is rejected, the order is canceled |
| 10042 | TRADE_RETCODE_LONG_ONLY | The request is rejected, because the "Only long positions are allowed" rule is set for the symbol (POSITION_TYPE_BUY) |
| 10043 | TRADE_RETCODE_SHORT_ONLY | The request is rejected, because the "Only short positions are allowed" rule is set for the symbol (POSITION_TYPE_SELL) |
| 10044 | TRADE_RETCODE_CLOSE_ONLY | The request is rejected, because the "Only position closing is allowed" rule is set for the symbol |
| 10045 | TRADE_RETCODE_FIFO_CLOSE | The request is rejected, because "Position closing is allowed only by FIFO rule" flag is set for the trading account (ACCOUNT_FIFO_CLOSE=true) |
| 10046 | TRADE_RETCODE_HEDGE_PROHIBITED | The request is rejected, because the "Opposite positions on a single symbol are disabled" rule is set for the trading account. For example, if the account has a Buy position, then a user cannot open a Sell position or place a pending sell order. The rule is only applied to accounts with hedging accounting system (ACCOUNT_MARGIN_MODE=ACCOUNT_MARGIN_MODE_RETAIL_HEDGING). |

### Trade Error Handling Example

```mql5
#include <Trade/Trade.mqh>

CTrade trade;

void OnTick()
{
   // Prepare trade request
   MqlTradeRequest request = {};
   MqlTradeResult result = {};

   request.action = TRADE_ACTION_DEAL;
   request.symbol = _Symbol;
   request.volume = 0.1;
   request.type = ORDER_TYPE_BUY;
   request.price = SymbolInfoDouble(_Symbol, SYMBOL_ASK);

   // Reset last error
   ResetLastError();

   // Send order
   if(!OrderSend(request, result))
   {
      int errorCode = GetLastError();
      string errorDesc = ErrorDescription(errorCode);

      Print("Order failed with error: ", errorCode, " - ", errorDesc);
      Print("Trade server return code: ", result.retcode);

      // Handle specific errors
      switch(result.retcode)
      {
         case TRADE_RETCODE_REQUOTE:
            // Handle requote - wait for new quotes
            break;

         case TRADE_RETCODE_NO_MONEY:
            // Handle insufficient funds
            Print("Insufficient funds to open position");
            break;

         case TRADE_RETCODE_MARKET_CLOSED:
            // Handle market closed
            Print("Market is closed");
            break;

         case TRADE_RETCODE_INVALID_VOLUME:
            // Handle invalid volume
            Print("Invalid volume. Lots: ", request.volume);
            break;
      }
   }
   else
   {
      Print("Order placed successfully. Ticket: ", result.order);
   }
}
```

---

## Runtime Errors

Runtime errors occur during program execution and can be retrieved using the `GetLastError()` function. These errors are stored in the predefined variable `_LastError`.

### Common Runtime Error Constants

MQL5 defines runtime error constants with the `ERR_` prefix. Common categories include:

- **Array Errors** (ERR_ARRAY_*): Invalid array operations
- **Account Errors** (ERR_ACCOUNT_*): Account-related issues
- **String Errors** (ERR_STRING_*): String manipulation problems
- **Trade Errors** (ERR_TRADE_*): Trading operation failures
- **Object Errors** (ERR_OBJECT_*): Graphical object issues
- **File Errors** (ERR_FILE_*): File operation problems

### GetLastError() Usage

```mql5
// Check for errors after an operation
double array[];

// Try to access without initialization - will cause error
int size = ArraySize(array);  // May cause runtime error
int errorCode = GetLastError();

if(errorCode != 0)
{
   Print("Error code: ", errorCode);
   Print("Error description: ", ErrorDescription(errorCode));

   // Reset error
   ResetLastError();
}
```

### Common Runtime Error Scenarios

#### Array Index Out of Range

```mql5
double prices[100];

// This will cause an array out of range error
for(int i = 0; i <= 100; i++)  // Should be i < 100
{
   prices[i] = Close[i];
}

if(GetLastError() == ERR_ARRAY_INDEX_OUT_OF_RANGE)
{
   Print("Array index out of range");
}
```

#### Division by Zero

```mql5
double value = 0.0;
double result = 100.0 / value;  // Will cause division by zero

int errorCode = GetLastError();
if(errorCode != 0)
{
   Print("Error: ", ErrorDescription(errorCode));
}
```

#### Invalid File Handle

```mql5
int handle = FileOpen("data.txt", FILE_READ|FILE_TXT);

if(handle == INVALID_HANDLE)
{
   int errorCode = GetLastError();
   Print("Failed to open file. Error: ", ErrorDescription(errorCode));
}
```

---

## Compiler Errors

Compiler errors prevent the program from being compiled successfully. These are shown in the MetaEditor "Errors" tab during compilation.

### File and Preprocessor Errors (100-109)

| Code | Description |
|------|-------------|
| 100 | File reading error |
| 101 | Error of opening an *.EX5 for writing |
| 103 | Not enough free memory to complete compilation |
| 104 | Empty syntactic unit unrecognized by compiler |
| 105 | Incorrect file name in #include |
| 106 | Error accessing a file in #include (probably the file does not exist) |
| 108 | Inappropriate name for #define |
| 109 | Unknown command of preprocessor (valid #include, #define, #property, #import) |

### Syntax Errors (110-199)

| Code | Description |
|------|-------------|
| 110 | Symbol unknown to compiler |
| 111 | Function not implemented (description is present, but no body) |
| 112 | Double quote (") omitted |
| 113 | Opening angle bracket (<) or double quote (") omitted |
| 114 | Single quote (') omitted |
| 115 | Closing angle bracket ">" omitted |
| 116 | Type not specified in declaration |
| 117 | No return operator or return is found not in all branches |
| 118 | Opening bracket of call parameters was expected |
| 119 | Error writing EX5 |
| 120 | Invalid access to an array |
| 121 | The function is not of void type and the return operator must return a value |
| 122 | Incorrect declaration of the destructor |
| 123 | Colon ":" is missing |
| 124 | Variable is already declared |
| 125 | Variable with such identifier already declared |
| 126 | Variable name is too long (> 250 characters) |
| 127 | Structure with such identifier already defined |
| 128 | Structure is not defined |
| 129 | Structure member with the same name already defined |
| 130 | No such structure member |
| 131 | Breached pairing of brackets |
| 132 | Opening parenthesis "(" expected |
| 133 | Unbalanced braces (no "}") |
| 134 | Difficult to compile (too much branching, internal stack levels are overfilled) |
| 135 | Error of file opening for reading |
| 136 | Not enough memory to download the source file into memory |
| 137 | Variable is expected |
| 138 | Reference cannot be initialized |
| 140 | Assignment expected (appears at declaration) |
| 141 | Opening brace "{" expected |
| 142 | Parameter can be a dynamic array only |
| 143 | Use of "void" type is unacceptable |
| 144 | No pair for ")" or "]", i.e. "(or" [ " is absent |
| 145 | No pair for "(or" [ ", i.e. ") "or"] " is absent |
| 146 | Incorrect array size |
| 147 | Too many parameters (> 64) |
| 149 | This token is not expected here |
| 150 | Invalid use of operation (invalid operands) |
| 151 | Expression of void type not allowed |
| 152 | Operator is expected |
| 153 | Misuse of break |
| 154 | Semicolon ";" expected |
| 155 | Comma "," expected |
| 156 | Must be a class type, not struct |
| 157 | Expression is expected |
| 158 | "non HEX character" found in HEX or too long number (number of digits> 511) |
| 159 | String-constant has more than 65534 characters |
| 160 | Function definition is unacceptable here |
| 161 | Unexpected end of program |
| 162 | Forward declaration is prohibited for structures |
| 163 | Function with this name is already defined and has another return type |
| 164 | Function with this name is already defined and has a different set of parameters |
| 165 | Function with this name is already defined and implemented |
| 166 | Function overload for this call was not found |
| 167 | Function with a return value of void type cannot return a value |
| 168 | Function is not defined |
| 170 | Value is expected |
| 171 | In case expression only integer constants are valid |
| 172 | The value of case in this switch is already used |
| 173 | Integer is expected |
| 174 | In #import expression file name is expected |
| 175 | Expressions are not allowed on global level |
| 176 | Omitted parenthesis ")" before ";" |
| 177 | To the left of equality sign a variable is expected |
| 178 | The result of expression is not used |
| 179 | Declaring of variables is not allowed in case |
| 180 | Implicit conversion from a string to a number |
| 181 | Implicit conversion of a number to a string |
| 182 | Ambiguous call of an overloaded function (several overloads fit) |
| 183 | Illegal else without proper if |
| 184 | Invalid case or default without a switch |
| 185 | Inappropriate use of ellipsis |
| 186 | The initializing sequence has more elements than the initialized variable |
| 187 | A constant for case expected |
| 188 | A constant expression required |
| 189 | A constant variable cannot be changed |
| 190 | Closing bracket or a comma is expected (declaring array member) |
| 191 | Enumerator identifier already defined |
| 192 | Enumeration cannot have access modifiers (const, extern, static) |
| 193 | Enumeration member already declared with a different value |
| 194 | There is a variable defined with the same name |
| 195 | There is a structure defined with the same name |
| 196 | Name of enumeration member expected |
| 197 | Integer expression expected |
| 198 | Division by zero in constant expression |
| 199 | Wrong number of parameters in the function |

### Parameter and Reference Errors (200-299)

| Code | Description |
|------|-------------|
| 200 | Parameter by reference must be a variable |
| 201 | Variable of the same type to pass by reference expected |
| 202 | A constant variable cannot be passed by a non-constant reference |
| 203 | Requires a positive integer constant |
| 204 | Failed to access protected class member |
| 205 | Import already defined in another way |
| 208 | Executable file not created |
| 209 | 'OnCalculate' entry point not found for the indicator |
| 210 | The continue operation can be used only inside a loop |
| 211 | Error accessing private (closed) class member |
| 213 | Method of structure or class is not declared |
| 214 | Error accessing private (closed) class method |
| 216 | Copying of structures with objects is not allowed |
| 218 | Index out of array range |
| 219 | Array initialization in structure or class declaration not allowed |
| 220 | Class constructor cannot have parameters |
| 221 | Class destructor can not have parameters |
| 222 | Class method or structure with the same name and parameters have already been declared |
| 223 | Operand expected |
| 224 | Class method or structure with the same name exists, but with different parameters (declaration!=implementation) |
| 225 | Imported function is not described |
| 226 | ZeroMemory() is not allowed for objects with protected members or inheritance |
| 227 | Ambiguous call of the overloaded function (exact match of parameters for several overloads) |
| 228 | Variable name expected |
| 229 | A reference cannot be declared in this place |
| 230 | Already used as the enumeration name |
| 232 | Class or structure expected |
| 235 | Cannot call 'delete' operator to delete the array |
| 236 | Operator 'while' expected |
| 237 | Operator 'delete' must have a pointer |
| 238 | There is 'default' for this 'switch' already |
| 239 | Syntax error |
| 240 | Escape-sequence can occur only in strings (starts with '\') |
| 241 | Array required - square bracket '[' does not apply to an array, or non arrays are passed as array parameters |
| 242 | Can not be initialized through the initialization sequence |
| 243 | Import is not defined |
| 244 | Optimizer error on the syntactic tree |
| 245 | Declared too many structures (try to simplify the program) |
| 246 | Conversion of the parameter is not allowed |
| 247 | Incorrect use of the 'delete' operator |
| 248 | It's not allowed to declare a pointer to a reference |
| 249 | It's not allowed to declare a reference to a reference |
| 250 | It's not allowed to declare a pointer to a pointer |
| 251 | Structure declaration in the list of parameter is not allowed |
| 252 | Invalid operation of typecasting |
| 253 | A pointer can be declared only for a class or structure |
| 256 | Undeclared identifier |
| 257 | Executable code optimizer error |
| 258 | Executable code generation error |
| 260 | Invalid expression for the 'switch' operator |
| 261 | Pool of string constants overfilled, simplify program |
| 262 | Cannot convert to enumeration |
| 263 | Do not use 'virtual' for data (members of a class or structure) |
| 264 | Cannot call protected method of class |
| 265 | Overridden virtual functions return a different type |
| 266 | Class cannot be inherited from a structure |
| 267 | Structure cannot be inherited from a class |
| 268 | Constructor cannot be virtual (virtual specifier is not allowed) |
| 269 | Method of structure cannot be virtual |
| 270 | Function must have a body |
| 271 | Overloading of system functions (terminal functions) is prohibited |
| 272 | Const specifier is invalid for functions that are not members of a class or structure |
| 274 | Not allowed to change class members in constant method |
| 276 | Inappropriate initialization sequence |
| 277 | Missed default value for the parameter (specific declaration of default parameters) |
| 278 | Overriding the default parameter (different values in declaration and implementation) |
| 279 | Not allowed to call non-constant method for a constant object |
| 280 | An object is necessary for accessing members (a dot for a non class/structure is specified) |
| 281 | The name of an already declared structure cannot be used in declaration |
| 284 | Unauthorized conversion (at closed inheritance) |
| 285 | Structures and arrays cannot be used as input variables |
| 286 | Const specifier is not valid for constructor/destructor |
| 287 | Incorrect string expression for a datetime |
| 288 | Unknown property (#property) |
| 289 | Incorrect value of a property |
| 290 | Invalid index for a property in #property |
| 291 | Call parameter omitted - <func (x,)> |
| 293 | Object must be passed by reference |
| 294 | Array must be passed by reference |
| 295 | Function was declared as exportable |
| 296 | Function was not declared as exportable |
| 297 | It is prohibited to export imported function |
| 298 | Imported function cannot have this parameter (prohibited to pass a pointer, class or structure containing a dynamic array, pointer, class, etc.) |
| 299 | Must be a class |

### Resource and Property Errors (300-413)

| Code | Description |
|------|-------------|
| 302 | Type mismatch |
| 303 | Extern variable is already initialized |
| 304 | No exported function or entry point found |
| 305 | Explicit constructor call is not allowed |
| 306 | Method was declared as constant |
| 307 | Method was not declared as constant |
| 308 | Incorrect size of the resource file |
| 309 | Incorrect resource name |
| 310 | Resource file opening error |
| 311 | Resource file reading error |
| 312 | Unknown resource type |
| 313 | Incorrect path to the resource file |
| 314 | The specified resource name is already used |
| 315 | Argument expected for the function-like macro |
| 316 | Unexpected symbol in macro definition |
| 317 | Error in formal parameters of the macro |
| 318 | Invalid number of parameters for a macro |
| 319 | Too many parameters for a macro |
| 320 | Too complex, simplify the macro |
| 321 | Parameter for EnumToString() can be only an enumeration |
| 322 | The resource name is too long |
| 323 | Unsupported image format (only BMP with 24 or 32 bit color depth is supported) |
| 324 | An array cannot be declared in operator |
| 325 | The function can be declared only in the global scope |
| 326 | The declaration is not allowed for the current scope |
| 327 | Initialization of static variables with the values of local variables is not allowed |
| 328 | Illegal declaration of an array of objects that do not have a default constructor |
| 329 | Initialization list allowed only for constructors |
| 330 | No function definition after initialization list |
| 331 | Initialization list is empty |
| 332 | Array initialization in a constructor is not allowed |
| 333 | Initializing members of a parent class in the initialization list is not allowed |
| 334 | Expression of the integer type expected |
| 335 | Memory required for the array exceeds the maximum value |
| 336 | Memory required for the structure exceeds the maximum value |
| 337 | Memory required for the variables declared on the global level exceeds the maximum value |
| 338 | Memory required for local variables exceeds the maximum value |
| 339 | Constructor not defined |
| 340 | Invalid name of the icon file |
| 341 | Could not open the icon file at the specified path |
| 342 | The icon file is incorrect and is not of the ICO format |
| 343 | Reinitialization of a member in a class/structure constructor using the initialization list |
| 344 | Initialization of static members in the constructor initialization list is not allowed |
| 345 | Initialization of a non-static member of a class/structure on a global level is not allowed |
| 346 | The name of the class/structure method matches the name of an earlier declared member |
| 347 | The name of the class/structure member matches the name of an earlier declared method |
| 348 | Virtual function cannot be declared as static |
| 349 | The const modifier is not allowed for static functions |
| 350 | Constructor or destructor cannot be static |
| 351 | Non-static member/method of a class or a structure cannot be accessed from a static function |
| 352 | An overload operation (+,-,[],++,-- etc.) is expected after the operator keyword |
| 353 | Not all operations can be overloaded in MQL5 |
| 354 | Definition does not match declaration |
| 355 | An invalid number of parameters is specified for the operator |
| 356 | Event handling function not found |
| 357 | Method cannot be exported |
| 358 | A pointer to the constant object cannot be normalized by a non-constant object |
| 359 | Class templates are not supported yet |
| 360 | Function template overload is not supported yet |
| 361 | Function template cannot be applied |
| 362 | Ambiguous parameter in function template (several parameter types can be applied) |
| 363 | Unable to determine the parameter type, by which the function template argument should be normalized |
| 364 | Incorrect number of parameters in the function template |
| 365 | Function template cannot be virtual |
| 366 | Function templates cannot be exported |
| 367 | Function templates cannot be imported |
| 368 | Structures containing the objects are not allowed |
| 369 | String arrays and structures containing the objects are not allowed |
| 370 | A static class/structure member must be explicitly initialized |
| 371 | Compiler limitation: the string cannot contain more than 65 535 characters |
| 372 | Inconsistent #ifdef/#endif |
| 373 | Object of class cannot be returned, copy constructor not found |
| 374 | Non-static members and methods cannot be used |
| 375 | OnTesterInit() impossible to use without OnTesterDeinit() |
| 376 | Redefinition of formal parameter '%s' |
| 377 | Macro __FUNCSIG__ and __FUNCTION__ cannot appear outside of a function body |
| 378 | Invalid returned type. For example, this error will be produced for functions imported from DLL that return structure or pointer. |
| 379 | Template usage error |
| 380 | Not used |
| 381 | Illegal syntax when declaring pure virtual function, only "=NULL" or "=0" are allowed |
| 382 | Only virtual functions can be declared with the pure-specifier ("=NULL" or "=0") |
| 383 | Abstract class cannot be instantiated |
| 384 | A pointer to a user-defined type should be applied as a target type for dynamic casting using the dynamic_cast operator |
| 385 | "Pointer to function" type is expected |
| 386 | Pointers to methods are not supported |
| 387 | Error – cannot define the type of a pointer to function |
| 388 | Type cast is not available due to private inheritance |
| 389 | A variable with const modifier should be initialized during declaration |
| 393 | Only methods with public access can be declared in an interface |
| 394 | Invalid nesting of an interface inside of another interface |
| 395 | An interface can only be derived from another interface |
| 396 | An interface is expected |
| 397 | Interfaces only support public inheritance |
| 398 | An interface cannot contain members |
| 399 | Interface objects cannot be created directly, only use inheritance |
| 400 | A specifier cannot be used in a forward declaration |
| 401 | Inheritance from the class is impossible, since it is declared with the final specifier |
| 402 | Cannot redefine a method declared with the final specifier |
| 403 | The final specifier can be applied only to virtual functions |
| 404 | The method marked by the override specifier actually does not override any base class function |
| 405 | A specifier is not allowed in defining a function, but only in declaring |
| 406 | Cannot cast the type to the specified one |
| 407 | The type cannot be used for a resource variable |
| 408 | Error in the project file |
| 409 | Cannot be used as a union member |
| 410 | Ambiguous choice for the name, the usage context should be explicitly defined |
| 411 | The structure cannot be used from DLL |
| 412 | Cannot call a function marked by the delete specifier |
| 413 | MQL4 is not supported. To compile this program, use MetaEditor from your MetaTrader 4 installation folder |

---

## Compiler Warnings

Compiler warnings are shown for informational purposes only and are not error messages. They indicate potential issues in code that should be reviewed but do not prevent compilation.

### Data and String Warnings (21-29)

| Code | Description |
|------|-------------|
| 21 | Incomplete record of a date in the datetime string |
| 22 | Wrong number in the datetime string for the date. Requirements: Year 1970 <= X <= 3000, Month 0 < X <= 12, Day 0 < X <= 31/30/28 (29) |
| 23 | Wrong number of datetime string for time. Requirements: Hour 0 <= X <24, Minute 0 <= X <60 |
| 24 | Invalid color in RGB format: one of RGB components is less than 0 or greater than 255 |
| 25 | Unknown character of the escape sequences. Known: \n \r \t \\ \" \' \X \x |
| 26 | Too large volume of local variables (> 512Kb) of the function, reduce the number |
| 29 | Enumeration already defined (duplication) - members will be added to the first definition |

### Declaration and Usage Warnings (30-50)

| Code | Description |
|------|-------------|
| 30 | Overriding macro |
| 31 | The variable is declared but is not used anywhere |
| 32 | Constructor must be of void type |
| 33 | Destructor must be of void type |
| 34 | Constant does not fit in the range of integers (X> _UI64_MAX | | X <_I64_MIN) and will be converted to the double type |
| 35 | Too long HEX - more than 16 significant characters (senior nibbles are cut) |
| 36 | No nibbles in HEX string "0x" |
| 37 | No function - nothing to be performed |
| 38 | A non-initialized variable is used |
| 41 | Function has no body, and is not called |
| 43 | Possible loss of data at typecasting. Example: int x = (double) z; |
| 44 | Loss of accuracy (of data) when converting a constant. Example: int x = M_PI |
| 45 | Difference between the signs of operands in the operations of comparison. Example: (char) c1> (uchar) c2 |
| 46 | Problems with function importing - declaration of #import is required or import of functions is closed |
| 47 | Too large description - extra characters will not be included in the executable file |
| 48 | The number of indicator buffers declared is less than required |
| 49 | No color to plot a graphical series in the indicator |
| 50 | No graphical series to draw the indicator |

### Event Handler Warnings (51-59)

| Code | Description |
|------|-------------|
| 51 | 'OnStart' handler function not found in the script |
| 52 | 'OnStart' handler function is defined with wrong parameters |
| 53 | 'OnStart' function can be defined only in a script |
| 54 | 'OnInit' function is defined with wrong parameters |
| 55 | 'OnInit' function is not used in scripts |
| 56 | 'OnDeinit' function is defined with wrong parameters |
| 57 | 'OnDeinit' function is not used in scripts |
| 58 | Two 'OnCalculate' functions are defined. OnCalculate () at one price array will be used |
| 59 | Overfilling detected when calculating a complex integer constant |

### Variable and Scope Warnings (60-72)

| Code | Description |
|------|-------------|
| 60 | Probably, the variable is not initialized |
| 61 | This declaration makes it impossible to refer to the local variable declared on the specified line |
| 62 | This declaration makes it impossible to refer to the global variable declared on the specified line |
| 63 | Cannot be used for static allocated array |
| 64 | This variable declaration hides predefined variable |
| 65 | The value of the expression is always true/false |
| 66 | Using a variable or bool type expression in mathematical operations is unsafe |
| 67 | The result of applying the unary minus operator to an unsigned ulong type is undefined |
| 68 | The version specified in the #property version property is unacceptable for the Market section; the correct format of #property version id "XXX.YYY" |
| 69 | Empty controlled statement found |
| 70 | Invalid function return type or incorrect parameters during declaration of the event handler function |
| 71 | An implicit cast of structures to one type is required |
| 72 | This declaration makes direct access to the member of a class declared in the specified string impossible. Access will be possible only with the scope resolution operation :: |

### Miscellaneous Warnings (73-87)

| Code | Description |
|------|-------------|
| 73 | Binary constant is too big, high-order digits will be truncated |
| 74 | Parameter in the method of the inherited class has a different const modifier, the derived function has overloaded the parent function |
| 75 | Negative or too large shift value in shift bitwise operation, execution result is undefined |
| 76 | Function must return a value |
| 77 | void function returns a value |
| 78 | Not all control paths return a value |
| 79 | Expressions are not allowed on a global scope |
| 80 | Check operator precedence for possible error; use parentheses to clarify precedence |
| 81 | Two OnCalculate() are defined. OHLC version will be used |
| 82 | Struct has no members, size assigned to 1 byte |
| 83 | Return value of the function should be checked |
| 84 | Resource indicator is compiled for debugging. That slows down the performance. Please recompile the indicator to increase performance |
| 85 | Too great character code in the string, must be in the range 0 to 65535 |
| 86 | Unrecognized character in the string |
| 87 | No indicator window property (setting the display in the main window or a subwindow) is defined. Property #property indicator_chart_window is applied |

---

## Error Handling Best Practices

### 1. Always Check Return Values

```mql5
// Good - Check return value
MqlTradeRequest request = {};
MqlTradeResult result = {};

if(OrderSend(request, result))
{
   // Success
   Print("Order placed: ", result.order);
}
else
{
   // Handle error
   Print("Order failed: ", GetLastError());
}

// Bad - Don't ignore return values
OrderSend(request, result);  // Error not checked!
```

### 2. Reset Errors Before Critical Operations

```mql5
// Reset error before operation
ResetLastError();

// Perform operation
double value = SymbolInfoDouble(symbol, PROPERTY_BID);

// Check for errors
if(GetLastError() != 0)
{
   Print("Error getting bid price");
}
```

### 3. Use ErrorDescription for User-Friendly Messages

```mql5
int errorCode = GetLastError();
if(errorCode != 0)
{
   string description = ErrorDescription(errorCode);
   Alert("Error ", errorCode, ": ", description);

   // Log to file
   int handle = FileOpen("errors.log", FILE_WRITE|FILE_TXT);
   if(handle != INVALID_HANDLE)
   {
      FileWriteString(handle, TimeToString(TimeCurrent()) + " - " +
                     errorCode + " - " + description + "\r\n");
      FileClose(handle);
   }
}
```

### 4. Implement Retry Logic for Transient Errors

```mql5
int maxAttempts = 3;
int attempts = 0;

while(attempts < maxAttempts)
{
   ResetLastError();

   if(OrderSend(request, result))
   {
      // Success
      break;
   }

   int errorCode = GetLastError();
   int tradeCode = result.retcode;

   // Retry on timeout
   if(tradeCode == TRADE_RETCODE_TIMEOUT && attempts < maxAttempts - 1)
   {
      attempts++;
      Sleep(1000);  // Wait 1 second
      continue;
   }

   // Other errors - don't retry
   Print("Order failed: ", errorCode, ", Trade code: ", tradeCode);
   break;
}
```

### 5. Validate Inputs Before Operations

```mql5
bool ValidateOrder(double volume, double price)
{
   // Check volume
   if(volume <= 0)
   {
      Print("Invalid volume");
      return false;
   }

   // Check price
   if(price <= 0)
   {
      Print("Invalid price");
      return false;
   }

   // Check funds
   double marginRequired;
   if(!OrderCalcMargin(ORDER_TYPE_BUY, _Symbol, volume, price, marginRequired))
   {
      Print("Failed to calculate margin");
      return false;
   }

   if(marginRequired > AccountInfoDouble(ACCOUNT_MARGIN_FREE))
   {
      Print("Insufficient funds. Required: ", marginRequired,
            ", Available: ", AccountInfoDouble(ACCOUNT_MARGIN_FREE));
      return false;
   }

   return true;
}
```

---

## Common Error Scenarios

### Scenario 1: Invalid Order Volume

```mql5
void PlaceOrder(double lots)
{
   // Check minimum lot
   double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   if(lots < minLot)
   {
      Print("Volume too small. Minimum: ", minLot);
      return;
   }

   // Check maximum lot
   double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   if(lots > maxLot)
   {
      Print("Volume too large. Maximum: ", maxLot);
      return;
   }

   // Proceed with order
   // ...
}
```

### Scenario 2: Market Closed

```mql5
bool IsMarketOpen()
{
   // Check if trading is allowed
   if(!SymbolInfoInteger(_Symbol, SYMBOL_TRADE_MODE))
   {
      Print("Trading disabled for symbol");
      return false;
   }

   // Check if market is open (simplified)
   MqlDateTime time;
   TimeToStruct(TimeCurrent(), time);

   // Forex: closed on weekends
   if(time.day_of_week == 0 || time.day_of_week == 6)
   {
      return false;
   }

   return true;
}
```

### Scenario 3: Connection Lost

```mql5
bool IsConnected()
{
   // Check terminal connection
   if(!TerminalInfoInteger(TERMINAL_CONNECTED))
   {
      Print("Terminal not connected");
      return false;
   }

   // Check trade server connection
   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
   {
      Print("Trade not allowed");
      return false;
   }

   return true;
}
```

### Scenario 4: Array Index Out of Range

```mql5
void SafeArrayAccess(double &array[], int index)
{
   // Check bounds
   if(index < 0 || index >= ArraySize(array))
   {
      Print("Array index out of range: ", index, ", Size: ", ArraySize(array));
      return;
   }

   // Safe access
   double value = array[index];
}
```

---

## See Also

- [Common Functions](common_functions.md) - GetLastError(), ResetLastError()
- [Trading Functions](trading_functions.md) - OrderSend(), OrderSendAsync()
- [Account Info](account_info.md) - Account properties and margin information
- [Market Info](market_info.md) - Symbol properties and trading conditions

---

## External Resources

### Official Documentation

- [Codes of Errors and Warnings](https://www.mql5.com/en/docs/constants/errorswarnings) - Main error codes documentation
- [Trade Server Return Codes](https://www.mql5.com/en/docs/constants/errorswarnings/enum_trade_return_codes) - Complete trade return codes
- [Runtime Errors](https://www.mql5.com/en/docs/constants/errorswarnings/errorcodes) - Runtime error codes
- [Compilation Errors](https://www.mql5.com/en/docs/constants/errorswarnings/errorscompile) - Compiler error codes
- [Compiler Warnings](https://www.mql5.com/en/docs/constants/errorswarnings/warningscompile) - Compiler warning codes
- [List of MQL5 Constants](https://www.mql5.com/en/docs/constant_indices) - All MQL5 constants
- [_LastError Predefined Variable](https://www.mql5.com/en/docs/predefined/_lasterror) - Last error variable documentation

### Community Resources

- [MQL5 Forum - Error Discussions](https://www.mql5.com/en/forum) - Community help with errors
- [ErrorDescription Library](https://www.mql5.com/en/code/79) - Library for error descriptions

---

**Last Updated:** 2025-02-01
**Total Error Codes Documented:** 400+
**Total Sections:** 8

---

## Notes

- Trade server return codes (10000-10046) are specific to trading operations
- Compiler errors (100-413) prevent compilation
- Compiler warnings (21-87) are informational only
- Runtime errors are retrieved using GetLastError()
- Always reset errors with ResetLastError() before critical operations
- Use ErrorDescription() to get human-readable error messages
