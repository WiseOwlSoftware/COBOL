      *>--- conformance-case
      *> id: 2014-RV-15_81-T1_2-control
      *> rules: [1989-RV-A.2.42.4-3,
      *>    2002-RV-15.71-T1.2, 2014-RV-15.81-T1.2, RV-15.88.1-T1.2]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> The control of 2014-RV-15_81-T1_2: the same program with
      *> the integer item I in place of N, so SUM is an integer function
      *> and may be the argument of FACTORIAL. SUM(1 3) is 4, whose
      *> factorial is 24.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T12SUMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC 9(4).
       01  R-E PIC ZZZ9.
       01  I PIC 9 VALUE 3.
       01  N PIC 9V9 VALUE 2.5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO R.
           COMPUTE R = FUNCTION FACTORIAL(FUNCTION SUM(1 I)).
           MOVE R TO R-E.
           DISPLAY R-E.
           IF N = 2.5 AND I = 3 DISPLAY "END".
           STOP RUN.
