      *>--- conformance-case
      *> id: 2002-SR-8_4_5-p5-2
      *> rules: [2002-SR-8.4.5-p5, SR-8.4.6.1-p4, 2014-SR-8.4.5-p5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5 p5 (References). A refusal: the rule forbids line
      *> 22 of the program below, and WiseOwl refuses it at 2002 with
      *> COBOL1639 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROGA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXDIG IS "0123456789ABCDEF".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W0 PIC X(2) VALUE "0F".
       PROCEDURE DIVISION.
           IF W0 IS HEXDIG
               DISPLAY "A HEX"
           END-IF
           STOP RUN.
       END PROGRAM PROGA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROGB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC X(2) VALUE "0F".
       PROCEDURE DIVISION.
           IF W1 IS HEXDIG
               DISPLAY "B HEX"
           END-IF
           GOBACK.
       END PROGRAM PROGB.
