      *>--- conformance-case
      *> id: 2002-AR-15_55_2-4-legal
      *> rules: [2002-AR-15.55.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.55.2 AR4 (NUMVAL-C function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NVCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W   PIC S9(3)V99.
       01 E1  PIC 999.99.
       01 E2  PIC 99.99-.
       PROCEDURE DIVISION.
           COMPUTE W = FUNCTION NUMVAL-C("$123.45")
           MOVE W TO E1
           DISPLAY E1
           COMPUTE W = FUNCTION NUMVAL-C(" $ 12.50CR")
           MOVE W TO E2
           DISPLAY E2
           STOP RUN.
