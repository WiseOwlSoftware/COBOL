      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_2-p1
      *> rules: [2002-GR-8.8.1.3.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.1.3.2 p1 (Standard arithmetic). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDADD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 10.
       01 B PIC V9(31)
           VALUE .0000000000000000000000000000005.
       01 R PIC V9(31).
       PROCEDURE DIVISION.
           COMPUTE R = (A + B) - A
           DISPLAY R
           STOP RUN.
