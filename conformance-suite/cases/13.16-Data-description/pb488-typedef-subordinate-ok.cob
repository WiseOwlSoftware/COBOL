*>--- conformance-case
*> id: pb488-typedef-subordinate-ok
*> rules: [2002-SR-13.14.2-14, 2014-SR-13.16.2-15, SR-13.16.3-15,
*>    2014-GR-13.18.33.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb488-typedef-subordinate:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-TYPEDEF-SUBORDINATE-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "X"
           STOP RUN.
