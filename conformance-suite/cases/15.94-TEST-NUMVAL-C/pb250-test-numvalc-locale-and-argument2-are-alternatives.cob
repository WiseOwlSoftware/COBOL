*>--- conformance-case
*> id: pb250-test-numvalc-locale-and-argument2-are-alternatives
*> rules: [FMT-15.94.2, 2014-FMT-15.87.1, 2002-FMT-15.76.1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb250-test-numvalc-locale-and-argument2-are-alternatives-control
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:15.94.2 (§2014:15.87.1, §2002:15.76.1): LOCALE with its locale-name and argument-2 are alternatives in one pair of
*> brackets, of which "the syntax element contained within the brackets or one of the alternatives" may be written
*> (§2023:5.2.6.2). The marked line has both.
*> Fails if the optional items are taken one after another in any number.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB250STK.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE LOC-1 IS SUITE-LOCALE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION TEST-NUMVAL-C ("USD1,234.56" "USD" LOCALE LOC-1) TO E *> <<
    DISPLAY "VALUE " E
    STOP RUN.
