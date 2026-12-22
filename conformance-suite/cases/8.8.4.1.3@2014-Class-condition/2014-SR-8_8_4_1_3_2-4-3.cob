      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_3_2-4-3
      *> rules: [2014-SR-8.8.4.1.3.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.3.2 SR4 (Class condition). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL6000 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D20C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS DIG IS "0" THRU "9".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NE PIC 9(3) VALUE 7.
       01  X PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF NE IS ALPHABETIC-UPPER
               DISPLAY "C T"
           ELSE
               DISPLAY "C F"
           END-IF
           GOBACK.
       END PROGRAM D20C.
