      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_6-3
      *> rules: [2002-GR-8.8.1.3.6-3, 2014-GR-8.8.1.3.6-3]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.6 GR3 (Standard arithmetic). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPNEG.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9 VALUE 2.
       01 N PIC S9 VALUE -2.
       01 R PIC 9.99.
       PROCEDURE DIVISION.
           COMPUTE R = B ** N
           DISPLAY R
           STOP RUN.
