      *>--- conformance-case
      *> id: 2014-SR-13_16_2-9-3
      *> rules: [2014-SR-13.16.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.16.2 SR9 (Data description entry). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0881 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S9TF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A OCCURS 2 VALUE "AB" "CD" FROM (1).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
