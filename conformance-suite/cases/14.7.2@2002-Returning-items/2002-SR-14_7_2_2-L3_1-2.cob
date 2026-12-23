      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-L3_1-2
      *> rules: [2002-SR-14.7.2.2-L3.1, 2014-SR-14.8.2.2-p2,
      *>    2014-SR-14.8.2.2-L3.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.2 SRL3.1 (Returning items). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1736 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC Z(4)9.99 LOCALE  SIZE IS 20.
       PROCEDURE DIVISION.
           CALL "SUBP" AS NESTED RETURNING X
           DISPLAY "MATCHED"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC Z(4)9.99 LOCALE  SIZE IS 30.
       PROCEDURE DIVISION RETURNING R.
           MOVE 5 TO R
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
