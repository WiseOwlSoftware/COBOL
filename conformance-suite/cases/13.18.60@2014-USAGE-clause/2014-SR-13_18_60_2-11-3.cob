      *>--- conformance-case
      *> id: 2014-SR-13_18_60_2-11-3
      *> rules: [2014-SR-13.18.60.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.2 SR11 (USAGE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1976 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CVOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
          88 C-NUL VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
