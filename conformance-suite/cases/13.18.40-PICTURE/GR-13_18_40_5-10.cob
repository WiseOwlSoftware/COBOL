      *>--- conformance-case
      *> id: GR-13_18_40_5-10
      *> rules: [GR-13.18.40.5-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.40.5 GR10 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.40.5 GR10) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ED   PIC Z(5)9.99 LOCALE SIZE 20
                   BLANK WHEN ZERO.
       01  WS-ZERO PIC S9(6)V99 VALUE 0.
       PROCEDURE DIVISION.
           MOVE WS-ZERO TO WS-ED
           IF WS-ED = SPACES
               DISPLAY "BLANK"
           ELSE
               DISPLAY "NOT BLANK"
           END-IF
           MOVE 0 TO WS-ED
           IF WS-ED = SPACES
               DISPLAY "BLANK"
           ELSE
               DISPLAY "NOT BLANK"
           END-IF
           STOP RUN.
