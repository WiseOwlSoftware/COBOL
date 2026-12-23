      *>--- conformance-case
      *> id: GR-8_8_4_2_11-p3
      *> rules: [GR-8.8.4.2.11-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.11. EC-LOCALE-INCOMPATIBLE is fatal: the run unit ends after the
      *> declarative.
       >>TURN EC-LOCALE-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLOCBAD-S8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NAT-LOC.
       SPECIAL-NAMES.
           ALPHABET NAT-LOC FOR NATIONAL IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N VALUE NX"D800".
       01 N2 PIC N VALUE N"B".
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
           IF N1 < N2
               DISPLAY "LESS"
           ELSE
               DISPLAY "NOT LESS"
           END-IF
           DISPLAY "AFTER"
           STOP RUN.
