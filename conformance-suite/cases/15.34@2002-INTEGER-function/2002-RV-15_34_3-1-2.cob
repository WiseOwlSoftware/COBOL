      *>--- conformance-case
      *> id: 2002-RV-15_34_3-1-2
      *> rules: [2002-RV-15.34.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.34.3 RV1 (INTEGER function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R1.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC -(3)9.
       01 A PIC S9V9(30) VALUE 4.999999999999999999999999999999.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION INTEGER (3 - 1 / 10 ** 40)
           DISPLAY R
           COMPUTE R = FUNCTION INTEGER (A + 0)
           DISPLAY R
           STOP RUN.
