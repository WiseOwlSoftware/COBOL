      *>--- conformance-case
      *> id: 2002-GR-14_8_38_3-4
      *> rules: [2002-GR-14.8.38.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.38.3 GR4 (STOP statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: How may a program observe whether a plain STOP RUN
      *> gave normal termination, when the 2002 text leaves this to OS
      *> capability and implementor mechanisms? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO WS-COUNT
           DISPLAY "COUNT " WS-COUNT
           DISPLAY "BEFORE STOP"
           STOP RUN.
       NEVER-PARA.
           DISPLAY "AFTER STOP"
           STOP RUN.
