      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_1-p2
      *> rules: [2002-GR-8.5.1.5.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.1 p2 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N1 PIC N(2).
          05 X1 PIC X(3).
       PROCEDURE DIVISION.
           IF ADDRESS OF G = ADDRESS OF N1
               DISPLAY "COINCIDENT"
           ELSE
               DISPLAY "NOT COINCIDENT"
           END-IF
           STOP RUN.
