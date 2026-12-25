      *>--- conformance-case
      *> id: GR-8_8_4_2_8-2
      *> rules: [GR-8.8.4.2.8-2, GR-8.8.4.2.8-p1, 2014-GR-8.8.4.1.1.7-2,
      *>    2014-GR-8.8.4.1.1.7-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.8 GR2 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B3 PIC 1(3) VALUE B"101".
       01 B5 PIC 1(5) VALUE B"10100".
       01 B6 PIC 1(5) VALUE B"10101".
       PROCEDURE DIVISION.
           IF B3 = B5
               DISPLAY "EQ1"
           ELSE
               DISPLAY "NE1"
           END-IF
           IF B3 = B6
               DISPLAY "EQ2"
           ELSE
               DISPLAY "NE2"
           END-IF
           IF B"1" = B5
               DISPLAY "EQ3"
           ELSE
               DISPLAY "NE3"
           END-IF
           STOP RUN.
