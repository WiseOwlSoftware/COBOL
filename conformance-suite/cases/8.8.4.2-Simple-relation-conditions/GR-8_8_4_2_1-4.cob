      *>--- conformance-case
      *> id: GR-8_8_4_2_1-4
      *> rules: [GR-8.8.4.2.1-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.1 GR4 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLREL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"1010".
       01 B2 PIC 1(4) VALUE B"1010".
       01 B3 PIC 1(4) VALUE B"0110".
       PROCEDURE DIVISION.
           IF B1 = B2
               DISPLAY "T1 EQUAL"
           ELSE
               DISPLAY "T1 UNEQUAL"
           END-IF
           IF B1 NOT = B3
               DISPLAY "T2 UNEQUAL"
           ELSE
               DISPLAY "T2 EQUAL"
           END-IF
           IF B3 = B"0110"
               DISPLAY "T3 EQUAL"
           ELSE
               DISPLAY "T3 UNEQUAL"
           END-IF
           IF B2 = B"0011"
               DISPLAY "T4 EQUAL"
           ELSE
               DISPLAY "T4 UNEQUAL"
           END-IF
           STOP RUN.
