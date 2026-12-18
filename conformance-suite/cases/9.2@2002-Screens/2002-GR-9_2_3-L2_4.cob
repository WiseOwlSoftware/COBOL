      *>--- conformance-case
      *> id: 2002-GR-9_2_3-L2_4
      *> rules: [2002-GR-9.2.3-L2.4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.3 GRL2.4 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Which condition arising during an ACCEPT screen sets CRT status
      *> 9xxx, and what is xxx? The 2002 text leaves both to the
      *> implementor, so can any portable program observe this rule?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTST9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CRT.
          05 WS-K1 PIC X.
             88 IMPL-COND VALUE "9".
             88 SUCCESSFUL VALUE "0".
          05 WS-XXX PIC 9(3).
       PROCEDURE DIVISION.
           MOVE "9123" TO WS-CRT
           IF IMPL-COND AND WS-XXX IS NUMERIC
              DISPLAY "UNSUCCESSFUL IMPLEMENTOR-DEFINED " WS-XXX
           ELSE
              DISPLAY "OTHER"
           END-IF
           IF NOT SUCCESSFUL
              DISPLAY "NOT SUCCESSFUL"
           END-IF
           STOP RUN.
