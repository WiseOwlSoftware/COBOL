      *>--- conformance-case
      *> id: FMT-13_18_8_2
      *> rules: [FMT-13.18.8.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.8.2 (BLANK WHEN ZERO clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.8.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC ZZ9 BLANK ZERO.
       01  WS-B PIC 999 BLANK WHEN ZERO.
       PROCEDURE DIVISION.
           MOVE 0 TO WS-A
           DISPLAY "[" WS-A "]"
           MOVE 7 TO WS-A
           DISPLAY "[" WS-A "]"
           MOVE 0 TO WS-B
           DISPLAY "[" WS-B "]"
           MOVE 42 TO WS-B
           DISPLAY "[" WS-B "]"
           STOP RUN.
