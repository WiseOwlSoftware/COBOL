*>--- conformance-case
*> id: numval_c_reads_what_the_locale_edits
*> rules: [AR-15.68.3-5, RV-15.68.4-3, 2014-RV-15.63.3-2,
*>    2002-RV-15.55.3-2, 2014-RV-15.6-T22.57, 2002-AR-15.55.2-6, 2014-AR-15.63.2-6,
*>    2002-RV-15.55-p1, 2014-RV-15.63-p1, 2002-AR-15.55.2-5]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.9, A.4.12]
*> source-format: free
*>---
*> With LOCALE the argument of NUMVAL-C is read by the category
*> LC_MONETARY of the locale (§2023:15.68.3 AR5): its currency symbol,
*> signs, separators and their places. An item edited by the same
*> category of the same locale (§2023:13.18.40.6) is such an argument in
*> every locale, so its value comes back, negative where the item holds
*> the negative sign of the locale (§2023:15.68.4 RV3). A compiler that
*> reads the default currency sign, the period and the minus sign alone
*> fails in at least one of the two locales, whose separators differ. The
*> last reference names a locale that is not available. Between them stands a
*> national argument-2, the currency string itself (§2014:15.6 Table 22).
>>TURN EC-LOCALE-MISSING CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. NVCEDIT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE
    LOCALE L2 IS SUITE-OTHER-LC-MONETARY
    LOCALE LX IS SUITE-LOCALE-MISSING.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E1 PIC N(24).
01 F1 PIC +$ZZZZ9.99 LOCALE IS L1 SIZE IS 24
   USAGE NATIONAL.
01 F2 PIC +$ZZZZ9.99 LOCALE IS L2 SIZE IS 24
   USAGE NATIONAL.
01 V PIC S9(5)V99.
01 E PIC -(5)9.99.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
H-P.
    DISPLAY "  MISSING".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    MOVE 1234.5 TO V PERFORM BOTH
    MOVE -1234.5 TO V PERFORM BOTH
    MOVE FUNCTION NUMVAL-C(N"EUR12.50" N"EUR") TO E DISPLAY E
    DISPLAY "NOT AVAILABLE"
    COMPUTE V = FUNCTION NUMVAL-C("5" LOCALE LX)
    DISPLAY "END"
    STOP RUN.
BOTH.
    MOVE V TO F1
    MOVE V TO F2
    MOVE F1 TO E1
    MOVE FUNCTION NUMVAL-C(E1 LOCALE L1) TO E DISPLAY E
    MOVE F2 TO E1
    MOVE FUNCTION NUMVAL-C(E1 LOCALE L2) TO E DISPLAY E
    MOVE FUNCTION NUMVAL-C(E1 LOCALE L2 ANYCASE) TO E DISPLAY E.
