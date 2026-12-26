*>--- conformance-case
*> id: numval_c_takes_the_string_of_the_only_currency_clause
*> rules: [AR-15.68.3-3, 2014-AR-15.63.2-4, 2002-AR-15.55.2-4]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:15.68.3 AR3 (§2014:15.63.2 AR4, §2002:15.55.2 AR4): without
*> argument-2 and LOCALE "there shall be only one currency string for
*> the compilation unit, either the default currency sign or a currency
*> string specified in the SPECIAL-NAMES paragraph".
*> The one clause specifies the string EUR and the currency symbol $.
*> The symbol is $ so that no clause for it is implied (§2023:12.3.7.3
*> SR25). So EUR may stand in argument-1, and $ is no character of its
*> formats (§2023:15.68.3 AR4): that argument has an incorrect value
*> and sets EC-ARGUMENT-FUNCTION to exist (§2023:15.3).
*> Fails if the function takes the currency symbol, or the default
*> currency sign, for the currency string: INCORRECT then stands under
*> THE STRING and not under THE SYMBOL.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. P7B3NVC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "$".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-STRING PIC X(8) VALUE "EUR 7.50".
01 W-SYMBOL PIC X(8) VALUE "$ 7.50".
01 E PIC ZZ9.99.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "INCORRECT".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    DISPLAY "THE STRING"
    MOVE 0 TO E
    MOVE FUNCTION NUMVAL-C (W-STRING) TO E
    DISPLAY E
    DISPLAY "THE SYMBOL"
    MOVE FUNCTION NUMVAL-C (W-SYMBOL) TO E
    DISPLAY "END"
    STOP RUN.
