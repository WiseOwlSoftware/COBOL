      *>--- conformance-case
      *> id: 2002-RV-15_72-p2
      *> rules: [2002-RV-15.79-p2, 2002-RV-15.79.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> VARIANCE is a numeric operand (§2002:15.79 p2): the mean of
      *> the squared differences from the mean (§2002:15.79.3 RV1), 32
      *> / 8 = 4 and 10 / 5 = 2. Divided by one argument less, the
      *> variance of a sample, they are 4.57 and 2.5.
      * VARIANCE IS A NUMERIC FUNCTION USED IN ARITHMETIC
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9V99.
       01 WS-B PIC 99V99.
       01 WS-EA PIC 9.99.
       01 WS-EB PIC 99.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-A = FUNCTION VARIANCE(2 4 4 4 5 5 7 9)
           MOVE WS-A TO WS-EA
           DISPLAY WS-EA
           COMPUTE WS-B = FUNCTION VARIANCE(1 2 3 4 5) * 3 + 0.5
           MOVE WS-B TO WS-EB
           DISPLAY WS-EB
           IF FUNCTION VARIANCE(1 2 3 4 5) = 2
               DISPLAY "NUMERIC OK"
           ELSE
               DISPLAY "NUMERIC BAD"
           END-IF
           IF FUNCTION VARIANCE(7) = 0
               DISPLAY "ONE ARGUMENT 0"
           ELSE
               DISPLAY "ONE ARGUMENT WRONG"
           END-IF
           STOP RUN.
