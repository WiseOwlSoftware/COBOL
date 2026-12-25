      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_3_2-2
      *> rules: [2014-SR-8.8.4.1.3.2-2, 2002-SR-8.8.4.1.3.2-6,
      *>    SR-8.8.4.4.3-2]
      *> requires: [A.4.9]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-8_8_4_1_3_2-2-control
      *>---
      *> §2014:8.8.4.1.3.2 SR2 (Class condition). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1669 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D18A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF X IS LOC
               DISPLAY "IN T"
           ELSE
               DISPLAY "IN F"
           END-IF
           GOBACK.
       END PROGRAM D18A.
