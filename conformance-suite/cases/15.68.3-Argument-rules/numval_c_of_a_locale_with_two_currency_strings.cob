*>--- conformance-case
*> id: numval_c_of_a_locale_with_two_currency_strings
*> rules: [AR-15.68.3-3, 2014-AR-15.63.2-4, 2002-AR-15.55.2-4]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> "If neither argument-2 nor the LOCALE keyword is specified, there
*> shall be only one currency string for the compilation unit"
*> (§2023:15.68.3 AR3, §2014:15.63.2 AR4, §2002:15.55.2 AR4). This unit
*> has two currency strings and its reference specifies LOCALE, so it is
*> allowed. A string of digits is an amount in every locale: the value
*> is 7. Fails if a unit of two currency strings is refused a reference
*> with LOCALE. The flagged test numval-c-without-argument-2-with-two-
*> currency-strings has a reference that specifies neither.
IDENTIFICATION DIVISION.
PROGRAM-ID. NVCLOC2.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "G"
    CURRENCY SIGN IS "GBP" WITH PICTURE SYMBOL "W".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC Z.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION NUMVAL-C("7" LOCALE) TO E
    DISPLAY "CURRENT LOCALE " E
    STOP RUN.
