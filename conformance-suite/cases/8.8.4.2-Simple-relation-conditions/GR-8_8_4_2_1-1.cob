      *>--- conformance-case
      *> id: GR-8_8_4_2_1-1
      *> rules: [GR-8.8.4.2.1-1, GR-8.8.4.2.1-p1, GR-8.8.4.2.4-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.1 GR1 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC 9(3)V99 VALUE 12.5.
       01 B1 PIC 9(5)V9 PACKED-DECIMAL VALUE 12.5.
       01 C1 PIC S99 VALUE -5.
       01 D1 PIC 9 VALUE 3.
       01 Z1 PIC S9 VALUE +0.
       01 Z2 PIC S9 SIGN LEADING SEPARATE VALUE -0.
       PROCEDURE DIVISION.
           IF A1 = B1
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF C1 < D1
               DISPLAY "LESS"
           ELSE
               DISPLAY "NOT LESS"
           END-IF
           IF A1 > 12.49999
               DISPLAY "GREATER"
           ELSE
               DISPLAY "NOT GREATER"
           END-IF
           IF Z1 = Z2
               DISPLAY "ZERO EQUAL"
           ELSE
               DISPLAY "ZERO UNEQUAL"
           END-IF
           STOP RUN.
