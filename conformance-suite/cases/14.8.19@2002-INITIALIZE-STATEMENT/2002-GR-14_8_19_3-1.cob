      *>--- conformance-case
      *> id: 2002-GR-14_8_19_3-1
      *> rules: [2002-GR-14.8.19.3-1, GR-14.9.20.4-1,
      *>    2014-GR-14.9.19.3-1, 2002-GR-14.8.19.3-2, 2014-GR-14.9.19.3-2, GR-14.9.20.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.19.3 GR1 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR1NG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
          05 NA PIC N(2) VALUE N"AB".
       01 R.
          05 RN PIC N(4) VALUE N"WXYZ".
          05 RX PIC X(2) VALUE "QQ".
       PROCEDURE DIVISION.
           INITIALIZE R REPLACING NATIONAL DATA BY NG.
           IF RN = N"AB  " DISPLAY "RN AB+NSPACES"
           ELSE DISPLAY "RN WRONG".
           DISPLAY "[" RX "]".
           STOP RUN.
