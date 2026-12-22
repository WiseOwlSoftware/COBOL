      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_1_2-3
      *> rules: [2014-SR-8.8.4.1.1.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.1.2 SR3 (Relation conditions). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL5995 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X VALUE "1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X1 = ALL B"1"
               DISPLAY "EQ T"
           ELSE
               DISPLAY "EQ F"
           END-IF
           GOBACK.
       END PROGRAM D03.
