*>--- conformance-case
*> id: pb1566_exp_result_range
*> rules: [RV-15.34.4-1, RV-15.35.4-1, DOC-A.1-179, 2014-RV-15.31.3-1]
*> accept: [2002, 2014]
*> requires: [2002-B.3-5, 2014-A.3-16]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: every line but EXP-BIG rests on the implementor's float-long range
*>   (§2002:13.16.58.3 GR12) and on whether the implementor checks the range of a native
*>   intermediate (§2002:14.6.4 GR4).
      *> kb/Work PB1566 - EXP / EXP10 whose returned value lies outside
      *> the range of the native intermediate it is formed in.
      *> §2002:15.29: "The EXP function returns an approximation of the value
      *> of e raised to the power of the argument"; §2002:15.30 the same of
      *> 10. Under native arithmetic §2002:15.3.1 makes "the characteristics
      *> and representation of the returned value" the implementor's,
      *> and WiseOwl COBOL's is binary64 (CONFORMANCE.md DOC-A.1-92); WiseOwl
      *> checks that range (DOC-A.1-179), so §2002:14.6.4 GR4 makes a value
      *> outside it the size error condition, EC-SIZE-OVERFLOW when farther
      *> from zero and EC-SIZE-UNDERFLOW when nearer to zero than the
      *> intermediate allows. ON SIZE ERROR therefore runs and the receiver
      *> keeps its value (§2002:14.6.4, SIZE ERROR phrase rule 1).
      *> EXP-BIG alone is fixed by the standard: e**1000 exceeds the largest
      *> value of R, PIC 9(3)V9(4) (§2002:14.6.4 GR3), so R keeps 5, shown
      *> through the numeric-edited RW.
      *> Expected values: Python decimal at 80 digits:
      *>   e**1000   = 1.97E+434  - past binary64
      *>   e**-1000  = 5.08E-435  - nonzero, rounds to 0
      *>   10**400   - past binary64 (float argument, the double arm)
      *>   10**-400  - rounds to 0 (float argument)
      *>   e**709    = 8.2184E+307 - inside the range: NOT ON SIZE ERROR
      *>   e**-740   = 4.19E-322  - a SUBNORMAL binary64, not an underflow
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1566EXPRANGE02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG  PIC 9(4)   VALUE 1000.
       01 NBIG PIC S9(4)  VALUE -1000.
       01 IN1  PIC 9(3)   VALUE 709.
       01 SUB  PIC S9(3)  VALUE -740.
       01 F400 USAGE FLOAT-LONG VALUE 400.
       01 FN4  USAGE FLOAT-LONG VALUE -400.
       01 F    USAGE FLOAT-LONG.
       01 R    PIC 9(3)V9(4).
       01 W    PIC 9.9(4).
       01 RW   PIC 9(3).9(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 5 TO R
           COMPUTE R = FUNCTION EXP (BIG)
               ON SIZE ERROR MOVE R TO RW
                             DISPLAY "EXP-BIG   SIZE ERROR R=" RW
               NOT ON SIZE ERROR DISPLAY "EXP-BIG   NOT ON"
           END-COMPUTE
           MOVE 7 TO F
           COMPUTE F = FUNCTION EXP (NBIG)
               ON SIZE ERROR MOVE F TO W
                             DISPLAY "EXP-NBIG  SIZE ERROR F=" W
               NOT ON SIZE ERROR DISPLAY "EXP-NBIG  NOT ON"
           END-COMPUTE
           MOVE 7 TO F
           COMPUTE F = FUNCTION EXP10 (F400)
               ON SIZE ERROR MOVE F TO W
                             DISPLAY "E10-F400  SIZE ERROR F=" W
               NOT ON SIZE ERROR DISPLAY "E10-F400  NOT ON"
           END-COMPUTE
           MOVE 7 TO F
           COMPUTE F = FUNCTION EXP10 (FN4)
               ON SIZE ERROR MOVE F TO W
                             DISPLAY "E10-FN4   SIZE ERROR F=" W
               NOT ON SIZE ERROR DISPLAY "E10-FN4   NOT ON"
           END-COMPUTE
           COMPUTE F = FUNCTION EXP (IN1) / 1.0E307
               ON SIZE ERROR DISPLAY "EXP-709   SIZE ERROR"
               NOT ON SIZE ERROR MOVE F TO W
                                 DISPLAY "EXP-709   NOT ON /E307=" W
           END-COMPUTE
           COMPUTE F = FUNCTION EXP (SUB)
               ON SIZE ERROR DISPLAY "EXP-SUB   SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "EXP-SUB   NOT ON"
           END-COMPUTE
           IF F > 0 DISPLAY "EXP-SUB   POSITIVE" END-IF
           STOP RUN.
