      *>--- conformance-case
      *> id: SR-7_3_22_3-4
      *> rules: [SR-7.3.22.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.22.3 SR4 (PUSH directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.3.22.3 SR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PUSHTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       01  WS-COUNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM 1 TIMES
       >>PUSH ALL
               ADD 1 TO WS-COUNT
               MOVE WS-COUNT TO WS-COUNT-E
               DISPLAY "PUSHED " WS-COUNT-E
       >>POP ALL
           END-PERFORM
           ADD 1 TO WS-COUNT
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "POPPED " WS-COUNT-E
           STOP RUN.
