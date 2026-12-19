      *>--- conformance-case
      *> id: SR-14_9_28_3-12
      *> rules: [SR-14.9.28.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.28.3 SR12 (PERFORM statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       01  WS-COUNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           PERFORM ADD-PARA
           PERFORM SHOW-SECTION
           DISPLAY "DONE"
           STOP RUN.
       ADD-PARA.
           ADD 1 TO WS-COUNT
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "PARA " WS-COUNT-E.
       SHOW-SECTION SECTION.
       SHOW-1.
           ADD 1 TO WS-COUNT
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "SECT1 " WS-COUNT-E.
       SHOW-2.
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "SECT2 " WS-COUNT-E.
