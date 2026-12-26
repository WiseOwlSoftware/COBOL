      *>--- conformance-case
      *> id: 2002-AR-15_55_2-5
      *> rules: [2002-AR-15.55.2-5, 2014-AR-15.63.2-5, AR-15.68.3-4,
      *>    2014-RV-15.63-p1, 2002-RV-15.55-p1, RV-15.68.4-2,
      *>    2014-RV-15.63.3-2, 2002-RV-15.55.3-2, 2014-FMT-15.63.1,
      *>    FMT-15.68.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.55.2 AR5 (NUMVAL-C function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> a) and b): CR and DB are "the letters 'CR' or 'DB' in uppercase
      *> or lowercase, or a combination of uppercase and lowercase", of
      *> an alphanumeric or a national argument.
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
           MOVE FUNCTION NUMVAL-C("5 CR") TO R
           DISPLAY R
           MOVE FUNCTION NUMVAL-C("5 cr") TO R
           DISPLAY R
           MOVE FUNCTION NUMVAL-C("5 DB") TO R
           DISPLAY R
           MOVE FUNCTION NUMVAL-C("5 db") TO R
           DISPLAY R
           MOVE FUNCTION NUMVAL-C(N"5 CR") TO R
           DISPLAY R
           MOVE FUNCTION NUMVAL-C(N"5 cr") TO R
           DISPLAY R
           MOVE FUNCTION NUMVAL-C(N"5 DB") TO R
           DISPLAY R
           MOVE FUNCTION NUMVAL-C(N"5 Db") TO R
           DISPLAY R
           STOP RUN.
