      *>--- conformance-case
      *> id: 2014-GR-11_7_3-5
      *> rules: [2014-GR-11.7.3-5, GR-11.7.4-5, 2002-GR-11.6.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The same rule at the other editions: 2002 11.6.3 GR5, 2023
      *> 11.7.4 GR5.
      *> §2014:11.7.3 GR5 (METHOD-ID paragraph). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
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
       01 OG.
          05 X PIC X(3) VALUE "OBJ".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 X PIC X(3) VALUE "MTH".
       PROCEDURE DIVISION.
           DISPLAY X OF OG.
       END METHOD SHOWIT.
       END OBJECT.
       END CLASS CB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R18M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CB.
       PROCEDURE DIVISION.
           INVOKE CB "NEW" RETURNING O.
           INVOKE O "SHOWIT".
           STOP RUN.
       END PROGRAM R18M.
