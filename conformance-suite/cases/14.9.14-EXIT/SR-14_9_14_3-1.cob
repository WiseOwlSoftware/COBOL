      *>--- conformance-case
      *> id: SR-14_9_14_3-1
      *> rules: [SR-14.9.14.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.14.3 SR1 (EXIT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       01  WS-COUNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM STEP-1 THRU STEP-EXIT 3 TIMES
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "COUNT=" WS-COUNT-E
           STOP RUN.
       STEP-1.
           ADD 1 TO WS-COUNT
           IF WS-COUNT = 2
               GO TO STEP-EXIT
           END-IF
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "STEP " WS-COUNT-E.
       STEP-EXIT.
           EXIT.
