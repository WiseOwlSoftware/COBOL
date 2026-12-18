      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_6-p1
      *> rules: [2002-GR-8.8.1.3.6-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.1.3.6 p1 (Standard arithmetic). An output test: the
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
       01 A    PIC 9 VALUE 2.
       01 B    PIC 9 VALUE 3.
       01 R    PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A ** B
           DISPLAY R
           COMPUTE R = B ** A
           DISPLAY R
           COMPUTE R = 2 ** 3 + 1
           DISPLAY R
           STOP RUN.
