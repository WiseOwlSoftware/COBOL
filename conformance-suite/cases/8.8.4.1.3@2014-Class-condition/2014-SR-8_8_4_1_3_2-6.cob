      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_3_2-6
      *> rules: [2014-SR-8.8.4.1.3.2-6, SR-8.8.4.4.3-6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-8_8_4_1_3_2-6-control
      *>---
      *> §2014:8.8.4.1.3.2 SR6 (Class condition). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2216 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D22.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(3) VALUE "123".
       01  N PIC 9(3) VALUE 123.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF X IS IN-ARITHMETIC-RANGE
               DISPLAY "R T"
           ELSE
               DISPLAY "R F"
           END-IF
           GOBACK.
       END PROGRAM D22.
