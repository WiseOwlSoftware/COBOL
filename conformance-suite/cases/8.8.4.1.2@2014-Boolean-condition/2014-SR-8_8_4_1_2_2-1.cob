      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_2_2-1
      *> rules: [2014-SR-8.8.4.1.2.2-1, 2002-SR-8.8.4.1.2.2-1,
      *>    SR-8.8.4.3.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-8_8_4_1_2_2-1-control
      *>---
      *> §2014:8.8.4.1.2.2 SR1 (Boolean condition). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1511 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D15.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B1 PIC 1 VALUE B"1".
       01  B8 PIC 1(8) VALUE B"00000000".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF B1 B-AND B8
               DISPLAY "X T"
           ELSE
               DISPLAY "X F"
           END-IF
           GOBACK.
       END PROGRAM D15.
