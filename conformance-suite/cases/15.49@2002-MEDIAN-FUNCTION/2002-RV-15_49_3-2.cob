      *>--- conformance-case
      *> id: 2002-RV-15_49_3-2
      *> rules: [2002-RV-15.49.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.49.3 RV2: "When the number of occurrences of
      *> argument-1 is even, the returned value is the arithmetic
      *> mean of the two middle values." In order 9 0 7 5 is 0 5 7 9,
      *> the middle values 5 and 7, the mean 6; without sorting the
      *> mean of the second and third is 3.5. 8 and 3 have 5.5. -4 1
      *> 10 2 -9 6 in order is -9 -4 1 2 6 10, the mean 1.5; without
      *> sorting it is 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MEDEVN.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(5)V9(4).
       01 R-E PIC -(5)9.9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R ROUNDED = FUNCTION MEDIAN (9 0 7 5)
           MOVE R TO R-E
           DISPLAY "FOUR " R-E
           COMPUTE R ROUNDED = FUNCTION MEDIAN (8 3)
           MOVE R TO R-E
           DISPLAY "TWO  " R-E
           COMPUTE R ROUNDED = FUNCTION MEDIAN (-4 1 10 2 -9 6)
           MOVE R TO R-E
           DISPLAY "SIX  " R-E
           STOP RUN.
