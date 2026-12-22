      *>--- conformance-case
      *> id: 2002-SR-10_2-3-2
      *> rules: [2002-SR-10.2-3, 2002-SR-10.2-4, 2014-SR-10.3-3,
      *>    2014-SR-10.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.2 SR3; §2002:10.2 SR4 (Structured compilation group).
      *> A refusal: the rule forbids line 6 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL0001 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2002 w2 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDPD.
       PROCEDURE DIVISION.
           DISPLAY "ORDER OK"
           STOP RUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       END PROGRAM ORDPD.
