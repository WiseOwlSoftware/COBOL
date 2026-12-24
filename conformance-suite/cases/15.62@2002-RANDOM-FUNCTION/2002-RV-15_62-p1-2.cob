      *>--- conformance-case
      *> id: 2002-RV-15_62-p1-2
      *> rules: [2002-RV-15.62-p1, 2014-RV-15.70-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.62 p1: "The RANDOM function returns a numeric value
      *> that is a pseudo-random number from a rectangular
      *> distribution." Ten thousand draws after one seed fall in ten
      *> equal bins; each bin holds between 800 and 1200, about 6.7
      *> standard deviations on either side of 1000. A function that
      *> returns a constant, or whose values stay in a part of the
      *> range or are not spread evenly, prints NOT RECTANGULAR. The
      *> sequence of a seed is fixed, so one implementation gives the
      *> same result in every run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RANDREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-R      PIC 9V9(9).
       01 W-I      PIC 9(5).
       01 W-K      PIC 9(2).
       01 W-BAD    PIC 9(2) VALUE 0.
       01 W-BAD-E  PIC Z9.
       01 W-TAB.
          05 W-BIN PIC 9(5) OCCURS 10 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ZERO TO W-TAB
           COMPUTE W-R = FUNCTION RANDOM (13)
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 10000
               COMPUTE W-R = FUNCTION RANDOM
               COMPUTE W-K = FUNCTION INTEGER (W-R * 10) + 1
               ADD 1 TO W-BIN (W-K)
           END-PERFORM
           PERFORM VARYING W-K FROM 1 BY 1 UNTIL W-K > 10
               IF W-BIN (W-K) < 800 OR W-BIN (W-K) > 1200
                   ADD 1 TO W-BAD
               END-IF
           END-PERFORM
           IF W-BAD = 0
               DISPLAY "RANDOM RECTANGULAR"
           ELSE
               MOVE W-BAD TO W-BAD-E
               DISPLAY "RANDOM NOT RECTANGULAR " W-BAD-E
           END-IF
           STOP RUN.
