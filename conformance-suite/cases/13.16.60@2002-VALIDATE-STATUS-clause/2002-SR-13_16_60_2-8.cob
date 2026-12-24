      *>--- conformance-case
      *> id: 2002-SR-13_16_60_2-8
      *> rules: [2002-SR-13.16.60.2-8, 2014-SR-13.18.62.2-9]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.2 SR8 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALSTAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  F1              PIC 9(3).
       01  WS-STAT.
           05  S1              PIC X
               VAL-STATUS IS "E" WHEN ERROR ON FORMAT FOR F1.
           05  S2              PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT FOR F1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO WS-STAT
           MOVE "ABC" TO WS-REC
           VALIDATE WS-REC
           DISPLAY "S1=" S1
           DISPLAY "S2=" S2
           STOP RUN.
