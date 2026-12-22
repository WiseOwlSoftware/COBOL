      *>--- conformance-case
      *> id: 2014-SR-10_6_2-4-7
      *> rules: [2014-SR-10.6.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:10.6.2 SR4 (COBOL compilation group). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2272 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. G1I.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       PROCEDURE DIVISION.
       END METHOD M.
       END INTERFACE G1I.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINP.
