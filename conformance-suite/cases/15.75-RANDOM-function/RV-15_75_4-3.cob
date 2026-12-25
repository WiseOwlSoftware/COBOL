      *>--- conformance-case
      *> id: RV-15_75_4-3
      *> rules: [RV-15.75.4-3, RV-15.6-T21.69, AR-15.75.3-2,
      *>    2014-RV-15.6-T22.64, 2014-AR-15.70.2-2, 2014-RV-15.70.3-3]
      *> accept: {from: 2014}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2023:15.75.4 RV3 (RANDOM function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.75.4 RV3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-TAB.
          05 A-VAL USAGE FLOAT-LONG OCCURS 5 TIMES.
       01 B-TAB.
          05 B-VAL USAGE FLOAT-LONG OCCURS 5 TIMES.
       01 I PIC 9.
       01 DIFF PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE A-VAL (1) = FUNCTION RANDOM (0)
           PERFORM VARYING I FROM 2 BY 1 UNTIL I > 5
               COMPUTE A-VAL (I) = FUNCTION RANDOM
           END-PERFORM
           COMPUTE B-VAL (1) = FUNCTION RANDOM (32767)
           PERFORM VARYING I FROM 2 BY 1 UNTIL I > 5
               COMPUTE B-VAL (I) = FUNCTION RANDOM
           END-PERFORM
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               IF A-VAL (I) NOT = B-VAL (I)
                   MOVE 1 TO DIFF
               END-IF
           END-PERFORM
           IF DIFF = 1
               DISPLAY "SEEDS 0 AND 32767 DISTINCT"
           ELSE
               DISPLAY "SEEDS 0 AND 32767 SAME"
           END-IF
           STOP RUN.
