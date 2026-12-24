*>--- conformance-case
*> id: pb502-value-range-alphabet-class-mismatch-ok
*> rules: [GR-13.18.63.4-18, SR-13.18.63.3-31, 2014-SR-13.18.63.2-26,
*>    2002-SR-13.16.61.2-23]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The control of pb502-value-range-alphabet-class-mismatch: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C28289EF67.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NREV IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC X VALUE "B".
           88 C-RANGE VALUE "A" THRU "C" IN NREV.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C-RANGE DISPLAY "IN" ELSE DISPLAY "OUT" END-IF
           STOP RUN.
