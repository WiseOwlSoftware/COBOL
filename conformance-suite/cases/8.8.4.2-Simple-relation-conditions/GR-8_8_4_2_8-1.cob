      *>--- conformance-case
      *> id: GR-8_8_4_2_8-1
      *> rules: [GR-8.8.4.2.8-1, GR-8.8.4.2.8-p1, 2014-GR-8.8.4.1.1.7-1,
      *>    2014-GR-8.8.4.1.1.7-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.8 GR1 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"1010".
       01 B2 PIC 1(4) VALUE B"1010".
       01 B3 PIC 1(4) VALUE B"0010".
       01 B4 PIC 1(4) VALUE B"1011".
       PROCEDURE DIVISION.
           IF B1 = B2
              DISPLAY "EQ1"
           ELSE
              DISPLAY "NE1"
           END-IF
           IF B1 = B3
              DISPLAY "EQ2"
           ELSE
              DISPLAY "NE2"
           END-IF
           IF B1 NOT = B4
              DISPLAY "NE3"
           ELSE
              DISPLAY "EQ3"
           END-IF
           IF B1 = B"1010"
              DISPLAY "EQ4"
           ELSE
              DISPLAY "NE4"
           END-IF
           STOP RUN.
