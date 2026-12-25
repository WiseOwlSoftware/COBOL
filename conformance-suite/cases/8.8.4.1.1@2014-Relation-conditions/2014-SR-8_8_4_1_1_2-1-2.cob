      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_1_2-1-2
      *> rules: [2014-SR-8.8.4.1.1.2-1, 2002-SR-8.8.4.1.1.2-1,
      *>    SR-8.8.4.2.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-8_8_4_1_1_2-1-2-control
      *>---
      *> §2014:8.8.4.1.1.2 SR1 (Relation conditions). A refusal: the
      *> rule forbids line 12 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1533 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1-STRONG-LITERAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-P TYPEDEF STRONG.
           05  PA PIC X(3).
       01  S1 TYPE T-P.
       01  S2 TYPE T-P.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO PA OF S1 PA OF S2
<<         IF S1 = "ABC"
               DISPLAY "EQ T"
           ELSE
               DISPLAY "EQ F"
           END-IF
           STOP RUN.
