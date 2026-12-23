      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-size-function
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-SIZE-OVERFLOW and EC-SIZE-UNDERFLOW by a function of
      *>   finite arguments. EXP, EXP10, SUM, MEAN, MEDIAN, MIDRANGE,
      *>   RANGE, VARIANCE, STANDARD-DEVIATION and PRESENT-VALUE have
      *>   the condition where the result or a sum in it is past the
      *>   range of binary64. The size error condition shows it: ON
      *>   SIZE ERROR is executed and the receiver keeps 7. Without
      *>   the phrase the run unit ends (2014-DOC-A_1-63-end-size-
      *>   function).
      *> An argument that is an infinity already is not an
      *>   overflow: the function has its ISO/IEC 60559 result and
      *>   execution goes on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63UF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B FLOAT-LONG VALUE 1.7E+308.
       01 M FLOAT-LONG VALUE -1.7E+308.
       01 V FLOAT-LONG VALUE 1.0E+300.
       01 W FLOAT-LONG.
       01 R FLOAT-LONG VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = FUNCTION EXP (1000)
             ON SIZE ERROR DISPLAY "EXP " R.
           COMPUTE R = FUNCTION EXP (-1000)
             ON SIZE ERROR DISPLAY "EXP NEAR ZERO " R.
           COMPUTE R = FUNCTION EXP10 (400)
             ON SIZE ERROR DISPLAY "EXP10 " R.
           COMPUTE R = FUNCTION SUM (B, B)
             ON SIZE ERROR DISPLAY "SUM " R.
           COMPUTE R = FUNCTION MEAN (B, B)
             ON SIZE ERROR DISPLAY "MEAN " R.
           COMPUTE R = FUNCTION MEDIAN (B, B)
             ON SIZE ERROR DISPLAY "MEDIAN " R.
           COMPUTE R = FUNCTION MIDRANGE (B, B)
             ON SIZE ERROR DISPLAY "MIDRANGE " R.
           COMPUTE R = FUNCTION RANGE (B, M)
             ON SIZE ERROR DISPLAY "RANGE " R.
           COMPUTE R = FUNCTION VARIANCE (V, 1)
             ON SIZE ERROR DISPLAY "VARIANCE " R.
           COMPUTE R = FUNCTION STANDARD-DEVIATION (V, 1)
             ON SIZE ERROR DISPLAY "DEVIATION " R.
           COMPUTE R = FUNCTION PRESENT-VALUE (0, B, B)
             ON SIZE ERROR DISPLAY "PRESENT-VALUE " R.
           COMPUTE W = B * 10.
           MOVE FUNCTION SUM (W, 1) TO R.
           IF R = W DISPLAY "SUM INFINITE".
           MOVE FUNCTION ABS (W) TO R.
           IF R = W DISPLAY "ABS INFINITE".
           MOVE FUNCTION EXP (W) TO R.
           IF R = W DISPLAY "EXP INFINITE".
           MOVE FUNCTION MEAN (W, 1) TO R.
           IF R = W DISPLAY "MEAN INFINITE".
           STOP RUN.
