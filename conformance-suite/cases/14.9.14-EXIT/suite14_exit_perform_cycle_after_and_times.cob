      *>--- conformance-case
      *> id: suite14_exit_perform_cycle_after_and_times
      *> rules: [2002-GR-14.8.13.3-10, 2014-GR-14.9.13.3-10,
      *>    GR-14.9.14.4-5, 2014-GR-14.9.27.3-8, 2002-GR-14.8.27.3-8,
      *>    GR-14.9.28.4-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.13.3 GR10 (§2002:14.8.13.3 GR10, §2023:14.9.14.4
      *> GR5b): control passes "to an implicit CONTINUE statement
      *> immediately preceding the END-PERFORM phrase", so the
      *> condition of TEST AFTER is still tested and a TIMES iteration
      *> still counts.
      *> A: TEST AFTER UNTIL N > 2, CYCLE at N = 2 and at N = 3. The
      *> CYCLE of N = 3 must reach the test, which ends the loop: one
      *> more iteration prints N = 4.
      *> B: TEST AFTER VARYING I FROM 1 BY 1 UNTIL I = 3, CYCLE at I =
      *> 3: the test ends the loop with I still 3.
      *> C: 4 TIMES, CYCLE in the second: four iterations are begun,
      *> three complete.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W9EA4069.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(2) VALUE 0.
       01 I PIC 9(2) VALUE 0.
       01 D PIC 9(2) VALUE 0.
       01 E PIC Z9.
       01 F PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM WITH TEST AFTER UNTIL N > 2
               ADD 1 TO N
               IF N = 2 OR N = 3 EXIT PERFORM CYCLE END-IF
               MOVE N TO E
               DISPLAY "A BODY" E
           END-PERFORM
           MOVE N TO E
           DISPLAY "A END" E
           PERFORM WITH TEST AFTER VARYING I FROM 1 BY 1 UNTIL I = 3
               IF I = 3 EXIT PERFORM CYCLE END-IF
               MOVE I TO E
               DISPLAY "B BODY" E
           END-PERFORM
           MOVE I TO E
           DISPLAY "B END" E
           MOVE 0 TO N
           PERFORM 4 TIMES
               ADD 1 TO N
               IF N = 2 EXIT PERFORM CYCLE END-IF
               ADD 1 TO D
           END-PERFORM
           MOVE N TO E
           MOVE D TO F
           DISPLAY "C BEGUN" E " COMPLETED" F
           STOP RUN.
