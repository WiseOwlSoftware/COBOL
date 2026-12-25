*>--- conformance-case
*> id: numval_c_by_a_declared_locale_control
*> rules: [AR-15.68.3-5, 2002-AR-15.55.2-6, 2014-AR-15.63.2-6]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2002:15.55.2 AR6 a), §2014:15.63.2 AR6 a) and §2023:15.68.3 AR5 a): "Locale-name-1, if
*> specified, shall be associated with a locale in the SPECIAL-NAMES
*> paragraph". L1 is. The control of numval-c-by-an-undeclared-locale. A
*> digit alone is an amount in every locale.
IDENTIFICATION DIVISION.
PROGRAM-ID. NVCLOCNM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC Z9.99.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION NUMVAL-C("5" LOCALE L1) TO E
    DISPLAY "VALUE " E
    STOP RUN.
