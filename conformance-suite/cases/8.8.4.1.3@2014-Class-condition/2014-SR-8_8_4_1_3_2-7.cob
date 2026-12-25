      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_3_2-7
      *> rules: [2014-SR-8.8.4.1.3.2-7, SR-8.8.4.4.3-7]
      *> requires: [A.3-17, A.3-22]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-8_8_4_1_3_2-7-control
      *>---
      *> §2014:8.8.4.1.3.2 SR7 (Class condition). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2215 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D23A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F1 USAGE FLOAT-LONG.
       01  F2 USAGE FLOAT-BINARY-64 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF F1 IS FLOAT-NOT-A-NUMBER
               DISPLAY "N T"
           ELSE
               DISPLAY "N F"
           END-IF
           GOBACK.
       END PROGRAM D23A.
