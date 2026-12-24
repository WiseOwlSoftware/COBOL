*>--- conformance-case
*> id: pb9181_test_numval_c_locale_partly_matching_currency
*> rules: [RV-15.94.4-1, 2014-RV-15.87.3-1, 2002-RV-15.76.3-1]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*> portable: unverified
*>---
*> §2023:15.94.4 RV1 (§2014:15.87.3 RV1, §2002:15.76.3 RV1) with the LOCALE phrase: the content shall be "in a format
*> consistent with the specifications of locale category LC_MONETARY" (§2023:15.68.3 AR5b), whose currency string may be
*> the first three characters of int_curr_symbol (USD for en-US, before the digits; EUR for de-DE, after them).
*>   A "USX5" en-US: U and S match, X does not -> 3
*>   B "US" en-US: valid but incomplete -> LENGTH + 1 = 3
*>   C "1.234,56 EUX" de-DE: X for the R of EUR -> 12
*>   D "1,234x" en-US: the content conforms up to x -> 6
*>   E "1,x" en-US: the comma may separate a group after 1, x is no digit of it -> 3
*>   F "1234,5" en-US: no group boundary falls after 1234 -> 5
*> NOT PORTABLE: which literals a LOCALE clause accepts, and the monetary format of the locale each names, are the implementor's
*> and the operating environment's (§2023:12.3.7.4 GR5); the positions shown are those of en-US and de-DE.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9181B.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE US IS "en-US"
    LOCALE GER IS "de-DE".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC 9(2).
01 RX REDEFINES R PIC X(2).
PROCEDURE DIVISION.
MAIN.
    MOVE FUNCTION TEST-NUMVAL-C("USX5" LOCALE US) TO R
    DISPLAY "A " RX
    MOVE FUNCTION TEST-NUMVAL-C("US" LOCALE US) TO R
    DISPLAY "B " RX
    MOVE FUNCTION TEST-NUMVAL-C("1.234,56 EUX" LOCALE GER) TO R
    DISPLAY "C " RX
    MOVE FUNCTION TEST-NUMVAL-C("1,234x" LOCALE US) TO R
    DISPLAY "D " RX
    MOVE FUNCTION TEST-NUMVAL-C("1,x" LOCALE US) TO R
    DISPLAY "E " RX
    MOVE FUNCTION TEST-NUMVAL-C("1234,5" LOCALE US) TO R
    DISPLAY "F " RX
    STOP RUN.
