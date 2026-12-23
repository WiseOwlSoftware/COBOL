      *>--- conformance-case
      *> id: SR-13_18_60_3-2
      *> rules: [SR-13.18.60.3-2, 2014-FMT-13.18.60.1,
      *>    2014-SR-13.18.60.2-2]
      *> accept: {from: 2014}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR2 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USAGEGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1 USAGE DISPLAY.
          05 A PIC 9(3) USAGE DISPLAY VALUE 123.
          05 B PIC X(2) DISPLAY VALUE "AB".
       01 G2 USAGE BINARY.
          05 N1 PIC 9(4) USAGE BINARY VALUE 40.
          05 N2 PIC 9(4) VALUE 2.
       01 R PIC 9(4).
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           DISPLAY G1
           COMPUTE R = N1 + N2
           MOVE R TO R-E
           DISPLAY R-E
           GOBACK.
