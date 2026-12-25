      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_1_3-1
      *> rules: [2002-GR-8.8.1.3.1.3-1, 2014-GR-8.8.1.3.1.3.1-p1,
      *>    2014-GR-8.8.1.3.1.3.1-1, 2014-GR-8.8.4.1.1.3-p3,
      *>    2002-GR-8.8.1.3-p1, 2014-GR-8.8.1.3-p1, 2002-GR-8.8.1.3.1.3-2]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.1.3 GR1 (Standard intermediate data item). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIDCMP.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       01  R-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD-MAX(
               .3333333333333333333333333333333,
               1 / 3) TO R
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
