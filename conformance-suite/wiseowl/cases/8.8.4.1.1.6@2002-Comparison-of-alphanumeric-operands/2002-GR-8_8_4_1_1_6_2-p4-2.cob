      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_6_2-p4-2
      *> rules: [2002-GR-8.8.4.1.1.6.2-p4, 2014-GR-8.8.4.1.1.6.2-p4,
      *>    2014-GR-14.6.12.1.5-T14.49]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.6.2 p4. A1 (1:1) splits a surrogate pair, a
      *> character the locale's collating sequence does not order
      *> (determination L6, docs/conformance/4/LOCALE.md). The
      *> comparison sets EC-LOCALE-INCOMPATIBLE, which is fatal: the
      *> declarative runs, then the run unit ends abnormally.
       >>TURN EC-LOCALE-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALNLOCBAD.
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
