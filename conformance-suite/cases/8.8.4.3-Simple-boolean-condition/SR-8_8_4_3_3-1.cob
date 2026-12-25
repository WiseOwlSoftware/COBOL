      *>--- conformance-case
      *> id: SR-8_8_4_3_3-1
      *> rules: [SR-8.8.4.3.3-1, 2014-GR-8.8.4.1.2.3-1, GR-8.8.4.3.4-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.3.3 SR1 (Simple boolean condition). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLCND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 VALUE B"1".
       01 B0 PIC 1 VALUE B"0".
       PROCEDURE DIVISION.
           IF B1
               DISPLAY "T1"
           ELSE
               DISPLAY "F1"
           END-IF
           IF B0
               DISPLAY "T2"
           ELSE
               DISPLAY "F2"
           END-IF
           IF B1 B-AND B0
               DISPLAY "T3"
           ELSE
               DISPLAY "F3"
           END-IF
           IF B1 B-OR B0
               DISPLAY "T4"
           ELSE
               DISPLAY "F4"
           END-IF
           IF B-NOT B0
               DISPLAY "T5"
           ELSE
               DISPLAY "F5"
           END-IF
           STOP RUN.
