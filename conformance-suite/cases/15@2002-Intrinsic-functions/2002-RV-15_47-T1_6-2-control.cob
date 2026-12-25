      *>--- conformance-case
      *> id: 2002-RV-15_47-T1_6-2-control
      *> rules: [2002-RV-15.47-T1.6, 2014-RV-15.55-T1.6, RV-15.59.1-T1.6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-RV-15_47-T1_6-2: the same program with
      *> the integer item I in place of N, so MAX is an integer function
      *> and may be the argument of FACTORIAL. MAX(1 3) is 3, whose
      *> factorial is 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T16MAXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC 9(4).
       01  R-E PIC ZZZ9.
       01  I PIC 9 VALUE 3.
       01  N PIC 9V9 VALUE 2.5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO R.
           COMPUTE R = FUNCTION FACTORIAL(FUNCTION MAX(1 I)).
           MOVE R TO R-E.
           DISPLAY R-E.
           IF N = 2.5 AND I = 3 DISPLAY "END".
           STOP RUN.
