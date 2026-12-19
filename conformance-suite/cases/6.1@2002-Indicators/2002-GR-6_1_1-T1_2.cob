      *>--- conformance-case
      *> id: 2002-GR-6_1_1-T1_2
      *> rules: [2002-GR-6.1.1-T1.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.1.1 Table 1 row 2 (Indicators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SLASHCMT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-COUNT PIC 9 VALUE 1.
       01  WS-COUNT-E PIC X.
000600 PROCEDURE DIVISION.
000700     DISPLAY "BEFORE".
000800/    DISPLAY "WRONG".
000900/    ADD 1 TO WS-COUNT.
001000     DISPLAY "AFTER".
           MOVE WS-COUNT TO WS-COUNT-E
001100     DISPLAY WS-COUNT-E.
001200     STOP RUN.
