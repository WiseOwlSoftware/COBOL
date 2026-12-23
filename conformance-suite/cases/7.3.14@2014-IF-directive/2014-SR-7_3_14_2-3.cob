      *>--- conformance-case
      *> id: 2014-SR-7_3_14_2-3
      *> rules: [2014-SR-7.3.14.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.14.2 SR3 (IF directive). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2691 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4M3.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>DEFINE V AS 1
       >>IF V = 1
           DISPLAY "A" >>ELSE
           DISPLAY "B"
       >>END-IF
           STOP RUN.
