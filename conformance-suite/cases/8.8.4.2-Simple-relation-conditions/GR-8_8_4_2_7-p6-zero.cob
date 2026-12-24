      *>--- conformance-case
      *> id: GR-8_8_4_2_7-p6-zero
      *> rules: [GR-8.8.4.2.7-p6]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.7. Zero-length operands under a locale sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCZERO-S8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS LOC-ALPHA.
       SPECIAL-NAMES.
           ALPHABET LOC-ALPHA FOR ALPHANUMERIC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 G1.
          05 T1 PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01 G2.
          05 T2 PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF G1 = G2
               DISPLAY "ZERO EQUAL"
           ELSE
               DISPLAY "ZERO NOT EQUAL"
           END-IF
           STOP RUN.
