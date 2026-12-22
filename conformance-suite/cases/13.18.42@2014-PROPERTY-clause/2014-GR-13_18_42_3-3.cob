      *>--- conformance-case
      *> id: 2014-GR-13_18_42_3-3
      *> rules: [2014-GR-13.18.42.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.42.3 GR3 (PROPERTY clause). A refusal: the rule
      *> forbids line 25 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0839 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1 PROPERTY IS FINAL.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS CB.

       IDENTIFICATION DIVISION.
       CLASS-ID. CS INHERITS FROM CB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SET PROPERTY N OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC 9.
       PROCEDURE DIVISION USING LK.
       MAIN.
           CONTINUE.
       END METHOD.
       END OBJECT.
       END CLASS CS.
