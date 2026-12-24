      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_8_2-p2
      *> rules: [2002-GR-8.8.4.1.1.8.2-p2, 2014-GR-8.8.4.1.1.8.2-p2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1.8.2 p2 (Comparison of national operands). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 pilot
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:8.8.4.1.1.8.2 p2: locale-based comparison proceeds by the
      *> LC_COLLATE algorithm ("apple" before "Zebra", which code order
      *> reverses), and two zero-length operands are equal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLOC2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS LOC-ALPHA.
       SPECIAL-NAMES.
           ALPHABET LOC-ALPHA FOR NATIONAL IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(5) VALUE N"apple".
       01 N2 PIC N(5) VALUE N"Zebra".
       01 C1 PIC 9 VALUE 0.
       01 C2 PIC 9 VALUE 0.
       01 G1 GROUP-USAGE NATIONAL.
          05 E1 PIC N OCCURS 0 TO 5 DEPENDING ON C1.
       01 G2 GROUP-USAGE NATIONAL.
          05 E2 PIC N OCCURS 0 TO 5 DEPENDING ON C2.
       PROCEDURE DIVISION.
           IF N1 < N2
               DISPLAY "LESS"
           ELSE
               DISPLAY "NOT LESS"
           END-IF
           IF G1 = G2
               DISPLAY "ZERO EQUAL"
           ELSE
               DISPLAY "ZERO NOT EQUAL"
           END-IF
           STOP RUN.
