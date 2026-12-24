      *>--- conformance-case
      *> id: 2002-RV-15_63_3-1
      *> rules: [2002-RV-15.63.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.63.3 RV1: the equivalent arithmetic expression is
      *> the maximum of the argument list less its minimum. RANGE of
      *> 3 10 -4 is 10 - (-4) = 14, of 8 5.5 is 2.5, and of one value
      *> 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNGMIN.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(5)V9(4).
       01 R-E PIC -(5)9.9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R ROUNDED = FUNCTION RANGE (3 10 -4)
           MOVE R TO R-E
           DISPLAY "THREE " R-E
           COMPUTE R ROUNDED = FUNCTION RANGE (8 5.5)
           MOVE R TO R-E
           DISPLAY "TWO   " R-E
           COMPUTE R ROUNDED = FUNCTION RANGE (6)
           MOVE R TO R-E
           DISPLAY "ONE   " R-E
           STOP RUN.
