*>--- conformance-case
*> id: pb250-test-numvalc-locale-and-argument2-are-alternatives-control
*> rules: [FMT-15.94.2, 2014-FMT-15.87.1, 2002-FMT-15.76.1]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> The control of pb250-test-numvalc-locale-and-argument2-are-alternatives: the same
*> program with argument-2 alone. The argument conforms, so the value is 0.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB250STC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE LOC-1 IS SUITE-LOCALE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION TEST-NUMVAL-C ("USD1,234.56" "USD") TO E
    DISPLAY "VALUE " E
    STOP RUN.
