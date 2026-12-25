      *>--- conformance-case
      *> id: 2002-GR-14_8_2_3-3
      *> rules: [2002-GR-14.8.2.3-3, 2014-GR-14.9.2.3-3,
      *>    2002-SR-14.6.6-2]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.2.3 GR3 (ADD statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDF3STD.
      *> §2002:14.8.2.3 GR3 under ARITHMETIC IS STANDARD: X OF G2 +
      *> X OF G1 = 10**30 + .5, 32 digits, exact (§2002:8.8.1.3.2);
      *> moved to S9(31) without ROUNDED it is rounded to 31 digits
      *> (§2002:8.8.1.3.1.3 item 3): 10**30 + 1. Native truncation
      *> would give 10**30.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 X PIC SV9 VALUE .5.
       01 G2.
          05 X PIC S9(31) VALUE 1000000000000000000000000000000.
       01 X-E PIC -9(31).
       PROCEDURE DIVISION.
           ADD CORRESPONDING G1 TO G2
           MOVE X OF G2 TO X-E
           DISPLAY "X=" X-E
           STOP RUN.
