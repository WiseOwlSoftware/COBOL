      *>--- conformance-case
      *> id: FMT-15_100_2
      *> rules: [FMT-15.100.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.100.2 (YEAR-TO-YYYY function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.100.3 AR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. YTOYYYY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CY PIC 9(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION CURRENT-DATE (1:4) TO WS-CY
           IF FUNCTION YEAR-TO-YYYY (4) =
              FUNCTION YEAR-TO-YYYY (4 50 WS-CY)
              DISPLAY "ONE ARGUMENT OK"
           ELSE
              DISPLAY "ONE ARGUMENT BAD"
           END-IF
           IF FUNCTION YEAR-TO-YYYY (4 30) =
              FUNCTION YEAR-TO-YYYY (4 30 WS-CY)
              DISPLAY "TWO ARGUMENTS OK"
           ELSE
              DISPLAY "TWO ARGUMENTS BAD"
           END-IF
           IF FUNCTION YEAR-TO-YYYY (4 50 1995) = 2004
              DISPLAY "THREE ARGUMENTS OK"
           ELSE
              DISPLAY "THREE ARGUMENTS BAD"
           END-IF
           STOP RUN.
