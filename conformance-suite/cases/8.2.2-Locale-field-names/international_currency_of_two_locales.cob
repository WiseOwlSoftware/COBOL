*>--- conformance-case
*> id: international_currency_of_two_locales
*> rules: [GR-8.2.2-T1, 2014-GR-8.2.1-T1, 2002-GR-8.2.1-T1, AR-15.68.3-5, 2014-AR-15.63.2-6, 2002-AR-15.55.2-6]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:8.2.2 table (§2014:8.2.1 and §2002:8.2.1 have the same
*> row): the field int_curr_symbol is the "international currency
*> symbol".
*> An argument of TEST-NUMVAL-C "may contain a currency string that
*> matches either locale field currency_symbol or the first three
*> characters of locale field int_curr_symbol" (§2023:15.68.3 AR5b.3;
*> §2014:15.63.2 AR6b.3, §2002:15.55.2 AR6b.3).
*> The program writes those three characters of the first locale
*> before an amount. The first locale takes them, and its
*> currency_symbol is another string. The second has neither of its
*> two symbols like them (the promise of the adapter).
IDENTIFICATION DIVISION.
PROGRAM-ID. INTCUR2.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE
    LOCALE L2 IS SUITE-OTHER-LC-MONETARY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  AMOUNT.
    05  CURRENCY-PART PIC X(3) VALUE SUITE-LOCALE-CURRENCY.
    05  FILLER        PIC X VALUE SPACE.
    05  FILLER        PIC X(2) VALUE "12".
PROCEDURE DIVISION.
MAIN-P.
    IF FUNCTION TEST-NUMVAL-C(AMOUNT LOCALE L1) = 0 DISPLAY "FIRST TAKES IT" ELSE DISPLAY "FIRST REFUSES IT" END-IF
    IF FUNCTION NUMVAL-C(AMOUNT LOCALE L1) = 12 DISPLAY "TWELVE" ELSE DISPLAY "ANOTHER VALUE" END-IF
    IF FUNCTION TEST-NUMVAL-C(AMOUNT LOCALE L2) = 0 DISPLAY "SECOND TAKES IT" ELSE DISPLAY "SECOND REFUSES IT" END-IF
    STOP RUN.
