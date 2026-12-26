      *>--- conformance-case
      *> id: numeric-function-as-an-integer-argument-control
      *> rules: [2014-SR-8.4.2.2.2-11, SR-8.4.3.2.3-11,
      *>    2014-SR-8.4.2.1.2-1, 2002-SR-8.4.2.1.2-1, SR-8.4.3.1.3-1,
      *>    2002-SR-8.4.2.2.2-10, 2014-SR-8.4.2.2.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> numeric-function-as-an-integer-argument:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFNINT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-F PIC 9V9 VALUE 6.5.
       01 W-R PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE W-R = FUNCTION FACTORIAL(FUNCTION INTEGER(W-F))
           IF W-R = 720
               DISPLAY "OK"
           END-IF
           STOP RUN.
