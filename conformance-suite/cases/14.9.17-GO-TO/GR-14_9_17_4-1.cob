      *>--- conformance-case
      *> id: GR-14_9_17_4-1
      *> rules: [GR-14.9.17.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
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
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START"
           GO TO TARGET-PARA.
       SKIPPED-PARA.
           DISPLAY "SKIPPED"
           ADD 1 TO WS-COUNT.
       TARGET-PARA.
           DISPLAY "TARGET"
           DISPLAY WS-COUNT
           STOP RUN.
