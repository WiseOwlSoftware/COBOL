      *>--- conformance-case
      *> id: GR-8_8_4_2_11-p2
      *> rules: [GR-8.8.4.2.11-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.11. A national comparison under a locale sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLOC2-S8.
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
