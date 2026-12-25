      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_1_1-p1
      *> rules: [2002-GR-8.8.1.3.1.1-p1, 2014-GR-8.8.1.3.1.1-p1,
      *>    2002-GR-14.6.6-4, 2014-GR-14.7.6-4]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.1.1 p1 (Standard intermediate data item). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDINT.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A        PIC 9(16) VALUE 9999999999999999.
       01  B        PIC 9(16) VALUE 9999999999999998.
       01  R        PIC 9(16) VALUE ZERO.
       01  R-E PIC ZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE R = A * A - A * B
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
