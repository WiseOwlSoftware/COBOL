      *>--- conformance-case
      *> id: 2002-GR-14_5_10-2
      *> rules: [2002-GR-14.5.10-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.10 GR2 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RUNEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START"
           PERFORM FINISH-PARA
           DISPLAY "AFTER PERFORM"
           GOBACK.
       FINISH-PARA.
           ADD 1 TO WS-COUNT
           DISPLAY "COUNT " WS-COUNT
           STOP RUN.
