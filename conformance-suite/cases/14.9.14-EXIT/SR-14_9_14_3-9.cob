      *>--- conformance-case
      *> id: SR-14_9_14_3-9
      *> rules: [SR-14.9.14.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.14.3 SR9 (EXIT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITSEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       01  WS-COUNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           PERFORM WORK-SEC
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "BACK " WS-COUNT-E
           STOP RUN.
       WORK-SEC SECTION.
       W1.
           ADD 1 TO WS-COUNT
           DISPLAY "IN"
           IF WS-COUNT = 1
               EXIT SECTION
           END-IF
           DISPLAY "NOT REACHED 1".
       W2.
           ADD 5 TO WS-COUNT
           DISPLAY "NOT REACHED 2".
