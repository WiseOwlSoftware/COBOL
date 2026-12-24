      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_7-p1
      *> rules: [2002-GR-8.8.1.3.7-p1, 2014-GR-8.8.1.3.7-p1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.7 p1 (Standard arithmetic). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UPLUS.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3) VALUE -7.
       01 R PIC S9(3) SIGN LEADING SEPARATE.
       01  R-E PIC +999.
       PROCEDURE DIVISION.
           COMPUTE R = + A
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = + (2 - 5) * 3
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
