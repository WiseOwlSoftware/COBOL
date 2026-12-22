      *>--- conformance-case
      *> id: GR-14_9_17_4-1
      *> rules: [GR-14.9.17.4-1, 2014-GR-14.9.16.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.17.4 GR1 (GO TO statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTOTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       01  WS-COUNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START"
           GO TO TARGET-PARA.
       SKIPPED-PARA.
           DISPLAY "SKIPPED"
           ADD 1 TO WS-COUNT.
       TARGET-PARA.
           DISPLAY "TARGET"
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY WS-COUNT-E
           STOP RUN.
