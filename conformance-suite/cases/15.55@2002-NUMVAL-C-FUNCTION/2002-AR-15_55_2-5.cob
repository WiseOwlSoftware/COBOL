      *>--- conformance-case
      *> id: 2002-AR-15_55_2-5
      *> rules: [2002-AR-15.55.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.55.2 AR5 (NUMVAL-C function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NVCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC -9(4).99.
       PROCEDURE DIVISION.
           MOVE FUNCTION NUMVAL-C(" $ 1,234.56 cR") TO R
           DISPLAY R
           MOVE FUNCTION NUMVAL-C("+$12.5") TO R
           DISPLAY R
           MOVE FUNCTION NUMVAL-C(".5") TO R
           DISPLAY R
           MOVE FUNCTION NUMVAL-C("1,234 Db") TO R
           DISPLAY R
           STOP RUN.
