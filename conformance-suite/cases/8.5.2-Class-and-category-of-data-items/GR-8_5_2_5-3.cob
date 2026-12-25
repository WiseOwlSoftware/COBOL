      *>--- conformance-case
      *> id: GR-8_5_2_5-3
      *> rules: [GR-8.5.2.5-3, GR-8.5.2.5-p2, GR-8.5.2.1-T2.3,
      *>    GR-8.5.2.1-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.5 GR3 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GROUP-USAGE BIT.
          05 F1 PIC 1(4) USAGE BIT VALUE B"1010".
          05 F2 PIC 1(4) USAGE BIT VALUE B"0011".
       PROCEDURE DIVISION.
           IF G = B"10100011"
              DISPLAY "BOOLEAN EQUAL"
           ELSE
              DISPLAY "NOT EQUAL"
           END-IF
           MOVE B"1111" TO F1
           IF G = B"11110011"
              DISPLAY "AFTER MOVE EQUAL"
           ELSE
              DISPLAY "AFTER MOVE NOT EQUAL"
           END-IF
           STOP RUN.
