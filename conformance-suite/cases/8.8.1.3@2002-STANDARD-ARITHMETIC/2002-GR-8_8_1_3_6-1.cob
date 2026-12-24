      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_6-1
      *> rules: [2002-GR-8.8.1.3.6-1, 2014-GR-8.8.1.3.6-1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.6 GR1 (Standard arithmetic). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPZERO.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OP1     PIC S9(3) VALUE 5.
       01  OP2     PIC S9(3) VALUE 0.
       01  RES     PIC 9(3)  VALUE 0.
       01  RES-E PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE RES = OP1 ** OP2
           MOVE RES TO RES-E
           DISPLAY RES-E
           STOP RUN.
