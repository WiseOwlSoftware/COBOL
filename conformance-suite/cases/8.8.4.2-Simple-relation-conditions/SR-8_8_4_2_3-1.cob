      *>--- conformance-case
      *> id: SR-8_8_4_2_3-1
      *> rules: [SR-8.8.4.2.3-1, 2014-SR-8.8.4.1.1.2-1, SR-8.8.4.2.3-2,
      *>    SR-8.8.4.2.3-4, 2014-SR-8.8.4.1.1.2-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The program collating sequence is STANDARD-1, so the order of the
      *> characters is not the implementor's.
      *> §2023:8.8.4.2.3 SR1 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:8.8.4.2.3 SR4 (§2014:8.8.4.1.1.2 SR4): "Strongly-typed
      *> group items that contain elementary items of class boolean"
      *> and the like "may be compared only for equality or
      *> inequality". P1 and P2 contain none, and W1 and W2, which do,
      *> are no strongly-typed groups: both pairs are compared with <.
      *> Fails if the operator is refused for either pair.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRGRP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ASCII-ORDER.
       SPECIAL-NAMES. ALPHABET ASCII-ORDER IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-PAIR TYPEDEF STRONG.
           05  PART-A    PIC X(3).
           05  PART-B    PIC 9(2).
       01  P1 TYPE T-PAIR.
       01  P2 TYPE T-PAIR.
       01  W1.
           05  PART-C    PIC 9 VALUE 1.
           05  PART-D    PIC 1(4) VALUE B"1111".
       01  W2.
           05  PART-C    PIC 9 VALUE 2.
           05  PART-D    PIC 1(4) VALUE B"0000".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO PART-A OF P1
           MOVE 12 TO PART-B OF P1
           MOVE "ABC" TO PART-A OF P2
           MOVE 12 TO PART-B OF P2
           IF P1 = P2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           MOVE 13 TO PART-B OF P2
           IF P1 < P2
               DISPLAY "LESS"
           ELSE
               DISPLAY "NOT LESS"
           END-IF
           IF P1 NOT = P2
               DISPLAY "DIFFERENT"
           ELSE
               DISPLAY "SAME"
           END-IF
           IF W1 < W2
               DISPLAY "WEAK LESS"
           ELSE
               DISPLAY "WEAK NOT LESS"
           END-IF
           STOP RUN.
