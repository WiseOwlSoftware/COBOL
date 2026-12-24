      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_4-p1
      *> rules: [2002-GR-8.8.1.3.4-p1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.4 p1 (Standard arithmetic). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULT32.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9V9(30) VALUE 1.000000000000000000000000000001.
       01 Z PIC 9.9(30).
       PROCEDURE DIVISION.
           COMPUTE Z = (X * X - 1)
               * 1000000000000000000000000000000
           DISPLAY Z
           STOP RUN.
