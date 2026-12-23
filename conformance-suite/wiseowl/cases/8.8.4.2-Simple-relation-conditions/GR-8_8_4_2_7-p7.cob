      *>--- conformance-case
      *> id: GR-8_8_4_2_7-p7
      *> rules: [GR-8.8.4.2.7-p7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.7. EC-LOCALE-INCOMPATIBLE is fatal: the run unit ends after the
      *> declarative.
       >>TURN EC-LOCALE-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALNLOCBAD-S8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS NAT-LOC.
       SPECIAL-NAMES.
           ALPHABET NAT-LOC FOR ALPHANUMERIC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC X(2) VALUE "😀".
       01 N2 PIC X VALUE "B".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-INCOMPATIBLE.
       D1-P.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "BEFORE"
           IF N1 (1:1) < N2
               DISPLAY "LESS"
           ELSE
               DISPLAY "NOT LESS"
           END-IF
           DISPLAY "AFTER"
           STOP RUN.
