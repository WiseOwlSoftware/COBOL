      *>--- conformance-case
      *> id: GR-8_8_4_2_7-2
      *> rules: [GR-8.8.4.2.7-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.7 GR2 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNEQLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHORT-ITEM   PIC X(3) VALUE "ABC".
       01  LONG-SPACES  PIC X(6) VALUE "ABC   ".
       01  LONG-OTHER   PIC X(6) VALUE "ABC  D".
       01  ALL-SPACE-S  PIC X(2) VALUE SPACES.
       01  ALL-SPACE-L  PIC X(7) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF SHORT-ITEM = LONG-SPACES
               DISPLAY "T1 EQUAL"
           ELSE
               DISPLAY "T1 NOT EQUAL"
           END-IF
           IF LONG-SPACES = SHORT-ITEM
               DISPLAY "T2 EQUAL"
           ELSE
               DISPLAY "T2 NOT EQUAL"
           END-IF
           IF SHORT-ITEM = LONG-OTHER
               DISPLAY "T3 EQUAL"
           ELSE
               DISPLAY "T3 NOT EQUAL"
           END-IF
           IF SHORT-ITEM = "ABC     "
               DISPLAY "T4 EQUAL"
           ELSE
               DISPLAY "T4 NOT EQUAL"
           END-IF
           IF ALL-SPACE-S = ALL-SPACE-L
               DISPLAY "T5 EQUAL"
           ELSE
               DISPLAY "T5 NOT EQUAL"
           END-IF
           IF SHORT-ITEM NOT = "ABCD"
               DISPLAY "T6 NOT EQUAL"
           ELSE
               DISPLAY "T6 EQUAL"
           END-IF
           STOP RUN.
