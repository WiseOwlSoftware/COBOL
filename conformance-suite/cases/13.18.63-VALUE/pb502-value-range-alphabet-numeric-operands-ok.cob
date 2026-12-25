*>--- conformance-case
*> id: pb502-value-range-alphabet-numeric-operands-ok
*> rules: [GR-13.18.63.4-18, SR-13.18.63.3-31, 2014-SR-13.18.63.2-26,
*>    2002-SR-13.16.61.2-23]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The control of pb502-value-range-alphabet-numeric-operands: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2E427C408.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 3.
           88 N-RANGE VALUE 1 THRU 9.
       PROCEDURE DIVISION.
       MAIN-P.
           IF N-RANGE DISPLAY "IN" ELSE DISPLAY "OUT" END-IF
           STOP RUN.
