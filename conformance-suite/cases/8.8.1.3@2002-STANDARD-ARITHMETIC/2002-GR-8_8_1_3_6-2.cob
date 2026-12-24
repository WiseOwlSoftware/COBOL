      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_6-2
      *> rules: [2002-GR-8.8.1.3.6-2, 2014-GR-8.8.1.3.6-2]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.6 GR2 (Standard arithmetic). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPTEST.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9V9 VALUE 1.5.
       01 E PIC 9 VALUE 4.
       01 R PIC 9.9999.
       PROCEDURE DIVISION.
           COMPUTE R = A ** 1
           DISPLAY R
           COMPUTE R = A ** 2
           DISPLAY R
           COMPUTE R = A ** 3
           DISPLAY R
           COMPUTE R = A ** E
           DISPLAY R
           STOP RUN.
