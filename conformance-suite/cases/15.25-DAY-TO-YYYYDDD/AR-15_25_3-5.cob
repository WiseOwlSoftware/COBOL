      *>--- conformance-case
      *> id: AR-15_25_3-5
      *> rules: [AR-15.25.3-5, 2014-AR-15.22.2-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.25.3 AR5 (DAY-TO-YYYYDDD function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.25.3 AR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DAYYDDD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y  PIC 9(4).
       01 R1 PIC 9(7).
       01 R2 PIC 9(7).
       01 D  PIC 9(3).
       01  D-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION CURRENT-DATE (1:4) TO Y
           COMPUTE R1 = FUNCTION DAY-TO-YYYYDDD (1001, 50)
           COMPUTE R2 = FUNCTION DAY-TO-YYYYDDD (1001, 50, Y)
           IF R1 = R2
              DISPLAY "SAME"
           ELSE
              DISPLAY "DIFF"
           END-IF
           COMPUTE D = FUNCTION MOD (R1, 1000)
           MOVE D TO D-E
           DISPLAY D-E
           STOP RUN.
