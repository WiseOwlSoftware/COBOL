*>--- conformance-case
*> id: pb1231-constant-length-cycle-ok
*> rules: [2002-SR-13.9.2-4, 2014-SR-13.10.2-4, SR-13.10.3-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1231-constant-length-cycle:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1231LCY-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS LENGTH OF W.
       01 W PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
