*>--- conformance-case
*> id: pb488-cond-var-strong-typedef-ok
*> rules: [2002-SR-13.14.2-22, 2014-SR-13.16.2-24, SR-13.16.3-24,
*>    FMT-13.16.2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb488-cond-var-strong-typedef:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-STRONG-TYPEDE-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T IS TYPEDEF STRONG.
          05 F1 PIC X(2).
       01 V TYPE T.
       PROCEDURE DIVISION.
           MOVE "AB" TO F1 OF V
           DISPLAY "OK"
           STOP RUN.
