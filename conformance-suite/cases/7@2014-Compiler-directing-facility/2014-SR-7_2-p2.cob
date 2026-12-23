      *>--- conformance-case
      *> id: 2014-SR-7_2-p2
      *> rules: [2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2 p2 (Compiler directing facility). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL9509 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r43 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPDIR.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1 = 2
       >>WIBBLE
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
