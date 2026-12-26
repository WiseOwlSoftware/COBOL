      *>--- conformance-case
      *> id: 2002-GR-14_8_40_3-1
      *> rules: [2002-GR-14.8.40.3-1, 2014-GR-14.9.40.3-1, 2002-SR-14.8.40.2-1,
      *>    2002-FMT-14.8.40.1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.40.3 GR1 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(31) VALUE 1000000000000000000000000000000.
       01 Y PIC V999 VALUE .001.
       01 W PIC S9(31) VALUE -1000000000000000000000000000000.
       01 Z PIC S9V999 VALUE 5.
       01 V PIC S9V999 VALUE 5.
       01 G PIC S9V999.
       01 ZD PIC -9.999.
       PROCEDURE DIVISION.
       MAIN-P.
           SUBTRACT X Y W FROM Z.
           MOVE Z TO ZD. DISPLAY "F1 Z=" ZD.
           SUBTRACT X Y W FROM V GIVING G.
           MOVE G TO ZD. DISPLAY "F2 G=" ZD.
           STOP RUN.
