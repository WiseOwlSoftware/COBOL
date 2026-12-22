      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-28
      *> rules: [2014-SR-13.18.38.2-28]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.2 SR28 (OCCURS clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1522 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> integer-5 equal to integer-4. Expect COBOL1522.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T PIC X OCCURS DYNAMIC CAPACITY IN C FROM 3 TO 3.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE C TO E.
           DISPLAY E.
           STOP RUN.
