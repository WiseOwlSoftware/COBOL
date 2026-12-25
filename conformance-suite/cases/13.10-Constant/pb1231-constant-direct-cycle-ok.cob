*>--- conformance-case
*> id: pb1231-constant-direct-cycle-ok
*> rules: [2002-SR-13.9.2-5, 2014-SR-13.10.2-5, SR-13.10.3-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1231-constant-direct-cycle:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1231DCY-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 J CONSTANT AS 1 + 1.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
