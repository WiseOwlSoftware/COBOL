      *>--- conformance-case
      *> id: 2002-GR-8_4-p1
      *> rules: [2002-GR-8.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4 p1 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 ITM PIC X(3) OCCURS 2 TIMES.
       01 FLAG PIC 9 VALUE 1.
          88 IS-ON VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO ITM OF GRP (1)
           DISPLAY ITM (1) (2:2)
           IF IS-ON
               DISPLAY "ON"
           END-IF
           STOP RUN.
