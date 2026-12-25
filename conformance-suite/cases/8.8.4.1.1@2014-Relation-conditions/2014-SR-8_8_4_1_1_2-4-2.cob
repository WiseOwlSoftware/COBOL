      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_1_2-4-2
      *> rules: [2014-SR-8.8.4.1.1.2-4, 2002-SR-8.8.4.1.1.2-4,
      *>    SR-8.8.4.2.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-8_8_4_1_1_2-4-legal-2
      *>---
      *> §2014:8.8.4.1.1.2 SR4 (Relation conditions). A refusal: the
      *> rule forbids line 15 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1535 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D04B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-G TYPEDEF STRONG.
           05  OB USAGE OBJECT REFERENCE.
           05  N PIC 9.
       01  A TYPE T-G.
       01  B TYPE T-G.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET OB OF A TO NULL
           SET OB OF B TO NULL
           MOVE 1 TO N OF A N OF B
<<         IF A < B
               DISPLAY "LT T"
           ELSE
               DISPLAY "LT F"
           END-IF
           GOBACK.
       END PROGRAM D04B.
