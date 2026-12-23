      *>--- conformance-case
      *> id: GR-8_2_1-p12
      *> rules: [GR-8.2.1-p12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.2.1 p12: an alphanumeric operand is converted for a national
      *> locale comparison.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLOC.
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
       01 A2 PIC X(5) VALUE "Zebra".
       PROCEDURE DIVISION.
           IF N1 < N2
               DISPLAY "LESS"
           ELSE
               DISPLAY "NOT LESS"
           END-IF
           IF N1 < A2
               DISPLAY "LESS AN"
           ELSE
               DISPLAY "NOT LESS AN"
           END-IF
           STOP RUN.
