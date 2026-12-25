      *>--- conformance-case
      *> id: GR-8_8_4_2_7-1
      *> rules: [GR-8.8.4.2.7-1, GR-8.8.4.2.7-p3,
      *>    2014-GR-8.8.4.1.1.6.1-1, GR-8.8.4.2.1-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.7 GR1 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS ASC.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(4) VALUE "ABCX".
       01 W-B PIC X(4) VALUE "ABDA".
       01 W-C PIC X(4) VALUE "ABCD".
       01 W-D PIC X(4) VALUE "ABCD".
       01 W-E PIC X(4) VALUE "ZAAA".
       01 W-F PIC X(4) VALUE "AZZZ".
       PROCEDURE DIVISION.
           IF W-A < W-B
               DISPLAY "T1 LESS"
           ELSE
               DISPLAY "T1 NOT LESS"
           END-IF
           IF W-C = W-D
               DISPLAY "T2 EQUAL"
           ELSE
               DISPLAY "T2 NOT EQUAL"
           END-IF
           IF W-E > W-F
               DISPLAY "T3 GREATER"
           ELSE
               DISPLAY "T3 NOT GREATER"
           END-IF
           IF W-B > W-A
               DISPLAY "T4 GREATER"
           ELSE
               DISPLAY "T4 NOT GREATER"
           END-IF
           STOP RUN.
