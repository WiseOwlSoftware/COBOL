*>--- conformance-case
*> id: locale_picture_currency_of_two_locales
*> rules: [2002-GR-13.16.38.4-9, 2014-GR-13.18.40.4-9, GR-13.18.40.5-9]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:13.18.40.5 GR9: "The locale category LC_MONETARY is used for
*> locale editing. The position, length, and character(s) used for the
*> currency symbol are determined from that locale category." The rule is
*> §2014:13.18.40.4 GR9 and §2002:13.16.38.4 GR9.
*> The two locales edit 12 by $Z9 in different ways (the promise of the
*> adapter). Each image differs from the one without the currency symbol,
*> so it holds a currency string, and NUMVAL-C, whose argument may contain
*> a currency string where the locale places it (§2023:15.68.3 AR5b.3),
*> takes each under its own locale. A compiler that writes the currency
*> sign of the program, or puts it in one place for every locale, gives one
*> image for both, or one that a locale does not take.
IDENTIFICATION DIVISION.
PROGRAM-ID. LOCCUR2.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE
    LOCALE L2 IS SUITE-OTHER-LC-MONETARY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  A1 PIC $Z9 LOCALE IS L1 SIZE IS 20 USAGE NATIONAL.
01  B1 PIC Z9 LOCALE IS L1 SIZE IS 20 USAGE NATIONAL.
01  A2 PIC $Z9 LOCALE IS L2 SIZE IS 20 USAGE NATIONAL.
01  B2 PIC Z9 LOCALE IS L2 SIZE IS 20 USAGE NATIONAL.
01  X  PIC N(20).
PROCEDURE DIVISION.
MAIN-P.
    MOVE 12 TO A1 B1 A2 B2
    IF A1 = A2 DISPLAY "ONE CURRENCY STRING" ELSE DISPLAY "TWO CURRENCY STRINGS" END-IF
    IF A1 = B1 DISPLAY "NONE OF L1" ELSE DISPLAY "ONE OF L1" END-IF
    IF A2 = B2 DISPLAY "NONE OF L2" ELSE DISPLAY "ONE OF L2" END-IF
    MOVE A1 TO X
    IF FUNCTION TEST-NUMVAL-C (X LOCALE L1) = 0 DISPLAY "L1 TAKES IT" ELSE DISPLAY "L1 REFUSES IT" END-IF
    IF FUNCTION NUMVAL-C (X LOCALE L1) = 12 DISPLAY "TWELVE" ELSE DISPLAY "NOT TWELVE" END-IF
    MOVE A2 TO X
    IF FUNCTION TEST-NUMVAL-C (X LOCALE L2) = 0 DISPLAY "L2 TAKES IT" ELSE DISPLAY "L2 REFUSES IT" END-IF
    IF FUNCTION NUMVAL-C (X LOCALE L2) = 12 DISPLAY "TWELVE" ELSE DISPLAY "NOT TWELVE" END-IF
    STOP RUN.
