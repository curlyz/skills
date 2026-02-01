# Account Information

## AccountInfoInteger

Returns the value of the corresponding account property.

```mql5
long AccountInfoInteger(
   int property_id  // Property identifier
   );
```

**Parameters:**
- `property_id`: [Property identifier](https://www.mql5.com/en/docs/constants/accountinformation/enum_account_info_integer)

**Return Value:**
Value of long type.

**Example:**
```mql5
if(AccountInfoInteger(ACCOUNT_LOGIN) == 123456)
  {
   //--- do something
  }
```

## AccountInfoDouble

Returns the value of the corresponding account property.

```mql5
double AccountInfoDouble(
   int property_id  // Property identifier
   );
```

**Parameters:**
- `property_id`: [Property identifier](https://www.mql5.com/en/docs/constants/accountinformation/enum_account_info_double)

**Return Value:**
Value of double type.

## AccountInfoString

Returns the value of the corresponding account property.

```mql5
string AccountInfoString(
   int property_id  // Property identifier
   );
```

**Parameters:**
- `property_id`: [Property identifier](https://www.mql5.com/en/docs/constants/accountinformation/enum_account_info_string)

**Return Value:**
Value of string type.

**Note:**
For the current account, the value of the ACCOUNT_CURRENCY property can be obtained using [AccountCurrency()](accountinformation/accountcurrency). For the current account, the name can be obtained using [AccountName()](accountinformation/accountname).
