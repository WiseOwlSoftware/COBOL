      *>--- conformance-case
      *> id: AR-15_68_3-1
      *> rules: [AR-15.68.3-1, RV-15.68.1-p2, 2014-AR-15.63.2-1, RV-15.6-T21.62]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.68.3 AR1 (NUMVAL-C function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVALC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(12) VALUE " $1,234.56 ".
       01 WS-OUT  PIC -9(4).99.
       PROCEDURE DIVISION.
           MOVE FUNCTION NUMVAL-C(WS-TEXT) TO WS-OUT
           DISPLAY WS-OUT
           MOVE FUNCTION NUMVAL-C("$45.00CR") TO WS-OUT
           DISPLAY WS-OUT
           MOVE FUNCTION NUMVAL-C("EUR12.50", "EUR") TO WS-OUT
           DISPLAY WS-OUT
           STOP RUN.
