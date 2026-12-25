*>--- conformance-case
*> id: numval-c-by-an-undeclared-locale
*> rules: [AR-15.68.3-5, 2002-AR-15.55.2-6, 2014-AR-15.63.2-6]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: numval_c_by_a_declared_locale_control
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2002:15.55.2 AR6 a), §2014:15.63.2 AR6 a) and §2023:15.68.3 AR5 a): "Locale-name-1, if
*> specified, shall be associated with a locale in the SPECIAL-NAMES
*> paragraph". No LOCALE clause names NOPE.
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
    MOVE FUNCTION NUMVAL-C("5" LOCALE NOPE) TO E *> <<
    DISPLAY "VALUE " E
    STOP RUN.
