      *>--- conformance-case
      *> id: 2002-GR-8_5_2_4-2-2
      *> rules: [2002-GR-8.5.2.4-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.4 GR2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by
      *> inventory-2002 w3 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-ITEM VALUE B"1011".
       PROCEDURE DIVISION.
           MOVE B"11" TO B-ITEM
           IF B-ITEM = B"1100"
               DISPLAY "ZERO FILL"
           ELSE
               DISPLAY "NOT ZERO FILL"
           END-IF
           STOP RUN.
