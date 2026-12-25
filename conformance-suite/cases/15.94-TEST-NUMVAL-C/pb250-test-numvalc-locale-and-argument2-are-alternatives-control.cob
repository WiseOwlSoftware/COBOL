*>--- conformance-case
*> id: pb250-test-numvalc-locale-and-argument2-are-alternatives-control
*> rules: [FMT-15.94.2, 2014-FMT-15.87.1, 2002-FMT-15.76.1]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> The control of pb250-test-numvalc-locale-and-argument2-are-alternatives: argument-2 alone is written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB250STC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TEST-NUMVAL-C("USD1,234.56" "USD") TO T
           IF T = 0 DISPLAY "VALID" ELSE DISPLAY "INVALID" END-IF
           STOP RUN.
