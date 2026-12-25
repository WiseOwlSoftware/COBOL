*>--- conformance-case
*> id: international_currency_of_two_locales
*> rules: [GR-8.2.2-T1, 2014-GR-8.2.1-T1, 2002-GR-8.2.1-T1, AR-15.68.3-5, 2014-AR-15.63.2-6, 2002-AR-15.55.2-6]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.9, A.4.12]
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
*> The currency string stands "in accordance with locale fields
*> p_cs_precedes and n_cs_precedes": the first locale has it before the
*> amount, and not after it (the same promise), so NUMVAL-C of the amount
*> with the three characters after it sets EC-ARGUMENT-FUNCTION to exist
*> (§2023:15.3, §2014:15.3, §2002:15.2). A compiler that takes a currency
*> string on either side in every locale gives 12.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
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
01  AMOUNT-FIRST.
    05  FILLER        PIC X(2) VALUE "12".
    05  FILLER        PIC X VALUE SPACE.
    05  CURRENCY-LAST PIC X(3) VALUE SUITE-LOCALE-CURRENCY.
01  V PIC 99.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "  " FUNCTION EXCEPTION-STATUS.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    IF FUNCTION TEST-NUMVAL-C(AMOUNT LOCALE L1) = 0 DISPLAY "FIRST TAKES IT" ELSE DISPLAY "FIRST REFUSES IT" END-IF
    IF FUNCTION NUMVAL-C(AMOUNT LOCALE L1) = 12 DISPLAY "TWELVE" ELSE DISPLAY "ANOTHER VALUE" END-IF
    IF FUNCTION TEST-NUMVAL-C(AMOUNT LOCALE L2) = 0 DISPLAY "SECOND TAKES IT" ELSE DISPLAY "SECOND REFUSES IT" END-IF
    DISPLAY "CURRENCY AFTER THE AMOUNT"
    MOVE FUNCTION NUMVAL-C(AMOUNT-FIRST LOCALE L1) TO V
    DISPLAY "END"
    STOP RUN.
