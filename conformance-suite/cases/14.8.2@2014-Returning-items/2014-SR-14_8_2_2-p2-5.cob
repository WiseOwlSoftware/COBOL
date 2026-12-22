      *>--- conformance-case
      *> id: 2014-SR-14_8_2_2-p2-5
      *> rules: [2014-SR-14.8.2.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.8.2.2 p2 (Returning items). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1736 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 repair-r2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(3) SIGN LEADING.
       PROCEDURE DIVISION.
       P.
           CALL "S" AS NESTED RETURNING X.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S COMMON.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC S9(3) SIGN TRAILING.
       PROCEDURE DIVISION RETURNING R.
           GOBACK.
       END PROGRAM S.
       END PROGRAM M.
