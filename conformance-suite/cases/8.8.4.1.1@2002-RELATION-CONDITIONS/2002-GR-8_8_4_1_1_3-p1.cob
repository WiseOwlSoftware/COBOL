      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_3-p1
      *> rules: [2002-GR-8.8.4.1.1.3-p1, 2014-GR-8.8.4.1.1.3-p1,
      *>    2014-GR-8.8.4.1.1.3-p2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-3, 2002-B.3-6, 2014-A.3-9, 2014-A.3-17]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.3 p1 (Relation conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC S9(4) USAGE DISPLAY VALUE 125.
       01 B  PIC S9(9) USAGE BINARY VALUE 125.
       01 C  PIC S9(7) USAGE PACKED-DECIMAL VALUE 125.
       01 Z1 PIC S9 VALUE ZERO.
       01 Z2 PIC 9 VALUE ZERO.
       PROCEDURE DIVISION.
           IF A = B
              DISPLAY "AB EQUAL"
           ELSE
              DISPLAY "AB UNEQUAL"
           END-IF
           IF B = C
              DISPLAY "BC EQUAL"
           ELSE
              DISPLAY "BC UNEQUAL"
           END-IF
           IF A = 0000125.000
              DISPLAY "LIT EQUAL"
           ELSE
              DISPLAY "LIT UNEQUAL"
           END-IF
           IF Z1 = Z2
              DISPLAY "ZERO EQUAL"
           ELSE
              DISPLAY "ZERO UNEQUAL"
           END-IF
           IF Z2 = -0
              DISPLAY "NEGZERO EQUAL"
           ELSE
              DISPLAY "NEGZERO UNEQUAL"
           END-IF
           STOP RUN.
