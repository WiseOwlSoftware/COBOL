      *>--- conformance-case
      *> id: numeric-function-as-an-integer-argument
      *> rules: [2014-SR-8.4.2.2.2-11, SR-8.4.3.2.3-11]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: numeric-function-as-an-integer-argument-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFNINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-F PIC 9V9 VALUE 6.5.
       01 W-R PIC 9(4).
       PROCEDURE DIVISION.
<<         COMPUTE W-R = FUNCTION FACTORIAL(FUNCTION ABS(W-F))
           IF W-R = 720
               DISPLAY "OK"
           END-IF
           STOP RUN.
