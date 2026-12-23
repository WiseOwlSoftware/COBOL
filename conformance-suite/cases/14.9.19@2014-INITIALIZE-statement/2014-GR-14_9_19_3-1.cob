      *>--- conformance-case
      *> id: 2014-GR-14_9_19_3-1
      *> rules: [2014-GR-14.9.19.3-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.19.3 GR1 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR1BS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SG GROUP-USAGE BIT.
          05 S1 PIC 1(2) VALUE B"01".
          05 S2 PIC 1(2) VALUE B"10".
       01 R.
          05 RB PIC 1(6) USAGE BIT VALUE B"111111".
          05 RX PIC X(2) VALUE "QQ".
       PROCEDURE DIVISION.
       MAIN-P.
      *> SG is one elementary boolean item: four positions, zero fill.
           INITIALIZE R REPLACING BOOLEAN DATA BY SG.
           DISPLAY "[" RB "][" RX "]".
           STOP RUN.
