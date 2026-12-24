      *>--- conformance-case
      *> id: 2002-SR-13_16_60_2-2
      *> rules: [2002-SR-13.16.60.2-2, 2014-SR-13.18.62.2-3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.2 SR2 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  WS-NUM          PIC 9(3).
       01  WS-STATS.
           05  WS-STAT         PIC X
               VALIDATE-STATUS IS "Y" WHEN ERROR ON FORMAT
               FOR WS-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO WS-REC
           MOVE "N" TO WS-STAT
           VALIDATE WS-REC
           DISPLAY "STAT=" WS-STAT
           STOP RUN.
