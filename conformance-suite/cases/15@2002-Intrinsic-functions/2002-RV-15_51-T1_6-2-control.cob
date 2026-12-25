      *>--- conformance-case
      *> id: 2002-RV-15_51-T1_6-2-control
      *> rules: [2002-RV-15.51-T1.6, 2014-RV-15.59-T1.6, RV-15.63.1-T1.6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-RV-15_51-T1_6-2: the same program with
      *> the integer item I in place of N, so MIN is an integer function
      *> and may be the argument of FACTORIAL. MIN(1 3) is 1, whose
      *> factorial is 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T16MINC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC 9(4).
       01  R-E PIC ZZZ9.
       01  I PIC 9 VALUE 3.
       01  N PIC 9V9 VALUE 2.5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO R.
           COMPUTE R = FUNCTION FACTORIAL(FUNCTION MIN(1 I)).
           MOVE R TO R-E.
           DISPLAY R-E.
           IF N = 2.5 AND I = 3 DISPLAY "END".
           STOP RUN.
