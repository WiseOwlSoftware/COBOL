      *>--- conformance-case
      *> id: 2002-SR-14_8_38_2-3
      *> rules: [2002-SR-14.8.38.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.38.2 SR3 (STOP statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 3 TO WS-COUNT
           DISPLAY "COUNT " WS-COUNT
           DISPLAY "BEFORE STOP"
           STOP RUN WITH NORMAL STATUS 0
           DISPLAY "AFTER STOP".
