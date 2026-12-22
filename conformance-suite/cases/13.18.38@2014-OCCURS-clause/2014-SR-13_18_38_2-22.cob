      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-22
      *> rules: [2014-SR-13.18.38.2-22]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.2 SR22 (OCCURS clause). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0856 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> the entry after the table is not subordinate to it and follows at an
      *> outer level. Violating line: 05 H PIC X. Expect COBOL0856.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 R.
          05 G.
             10 T PIC X OCCURS 1 TO 3 DEPENDING ON N.
          05 H PIC X.
       PROCEDURE DIVISION.
       MAIN.
           CONTINUE.
           STOP RUN.
