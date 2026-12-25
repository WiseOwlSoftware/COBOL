      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_1_2-2
      *> rules: [2014-SR-8.8.4.1.1.2-2, 2014-SR-8.8.4.1.1.2-5,
      *>    2002-SR-8.8.4.1.1.2-5, SR-8.8.4.2.3-2, SR-8.8.4.2.3-5,
      *>    2002-SR-8.8.4.1.1.2-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-8_8_4_1_1_2-2-control
      *>---
      *> §2014:8.8.4.1.1.2 SR2; §2014:8.8.4.1.1.2 SR5 (Relation
      *> conditions). A refusal: the rule forbids line 10 of the program
      *> below, and WiseOwl refuses it at 2014 with COBOL0868 there; a
      *> compiler that accepts it fails. Placed from written and run by
      *> inventory-2014 r7 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O1 USAGE OBJECT REFERENCE.
       01  N1 PIC 9 VALUE 1.
       01  N2 PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF O1 = N1
               DISPLAY "EQ T"
           ELSE
               DISPLAY "EQ F"
           END-IF
           GOBACK.
       END PROGRAM D02.
