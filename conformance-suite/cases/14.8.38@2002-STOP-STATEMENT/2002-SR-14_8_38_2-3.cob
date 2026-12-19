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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR1:
      *> a STOP statement in a consecutive sequence of imperative
      *> statements within a sentence shall appear as the last
      *> statement; here DISPLAY follows it before the period; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       01 WS-EDIT PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 3 TO WS-COUNT
           MOVE WS-COUNT TO WS-EDIT
           DISPLAY "COUNT " WS-EDIT
           DISPLAY "BEFORE STOP"
           STOP RUN WITH NORMAL STATUS 0.
           DISPLAY "AFTER STOP".
           STOP RUN.
