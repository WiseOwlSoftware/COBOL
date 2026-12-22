      *>--- conformance-case
      *> id: 2014-GR-9_3_6-L3_1-2
      *> rules: [2014-GR-9.3.6-L3.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.3.6 GRL3.1 (Objects). A refusal: the rule forbids line
      *> 13 of the program below, and WiseOwl refuses it at 2014 with
      *> COBOL0828 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S16TA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S16TAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S16TAC.
       01 X PIC X VALUE "X".
       PROCEDURE DIVISION.
           INVOKE S16TAC "NEW" RETURNING O.
           INVOKE O "M" USING X X.
           STOP RUN.
       END PROGRAM S16TA.
       IDENTIFICATION DIVISION.
       CLASS-ID. S16TAC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X.
       PROCEDURE DIVISION USING P.
           DISPLAY "M " P.
       END METHOD M.
       END OBJECT.
       END CLASS S16TAC.
