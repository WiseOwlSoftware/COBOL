      *>--- conformance-case
      *> id: 2014-GR-9_3_6-L3_1-5
      *> rules: [2014-GR-9.3.6-L3.1, 2014-SR-14.8.2-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.3.6 GRL3.1 (Objects). A refusal: the rule forbids line
      *> 14 of the program below, and WiseOwl refuses it at 2014 with
      *> COBOL0828 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6P8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S6A.
       01 X PIC X VALUE "X".
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE S6A "NEW" RETURNING O.
           INVOKE O "N" RETURNING X.
           STOP RUN.
       END PROGRAM S6P8.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. R.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RV PIC X.
       PROCEDURE DIVISION RETURNING RV.
           MOVE "R" TO RV.
       END METHOD R.
       METHOD-ID. N.
       PROCEDURE DIVISION.
           DISPLAY "N RAN".
       END METHOD N.
       METHOD-ID. O.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X.
       01 B PIC X.
       01 C PIC X.
       PROCEDURE DIVISION USING A OPTIONAL B C.
           DISPLAY "O RAN".
       END METHOD O.
       METHOD-ID. Q.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X.
       01 B PIC X.
       01 C PIC X.
       PROCEDURE DIVISION USING A OPTIONAL B OPTIONAL C.
           DISPLAY "Q RAN".
       END METHOD Q.
       END OBJECT.
       END CLASS S6A.
