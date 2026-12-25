      *>--- conformance-case
      *> id: 2002-RV-15_69_3-5-2
      *> rules: [2002-RV-15.69.3-5, 2014-GR-8.1.4-p2, 2014-FMT-15.79.1,
      *>    2002-GR-8.1.4-p2, 2002-FMT-15.69.1]
      *> accept: [2002, 2014]
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:15.69.3 RV5 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:15.69.3 RV5: the arguments are compared by the ordering
      *> table (ISO/IEC 14651:2001), not character by character. "a"
      *> precedes "B" at the first (base letter) level of any 14651
      *> table; code points give "a" (97) after "B" (66).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC X.
       01 R2 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION STANDARD-COMPARE ("a" "B") TO R1
           MOVE FUNCTION STANDARD-COMPARE ("B" "a") TO R2
           DISPLAY R1 R2
           STOP RUN.
