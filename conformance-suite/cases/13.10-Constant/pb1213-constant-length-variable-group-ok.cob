*>--- conformance-case
*> id: pb1213-constant-length-variable-group-ok
*> rules: [2014-SR-13.10.2-12, SR-13.10.3-12]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb1213-constant-length-variable-group:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1213CL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(2).
          05 W PIC X.
       01 K CONSTANT AS LENGTH OF G.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
