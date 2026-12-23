      *>--- conformance-case
      *> id: 2014-SR-8_7_4-p1
      *> rules: [2014-SR-8.7.4-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.7.4 p1 (Operators). A refusal: the rule forbids line 31
      *> of the program below, and WiseOwl refuses it at 2014 with
      *> COBOL2993 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2014 r29 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. INVC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETNAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(7).
       PROCEDURE DIVISION RETURNING R.
           MOVE "ACCOUNT" TO R.
       END METHOD GETNAME.
       END OBJECT.
       END CLASS INVC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 USAGE OBJECT REFERENCE INVC.
       01 W  PIC X(7).
       PROCEDURE DIVISION.
           INVOKE INVC "NEW" RETURNING A1
           MOVE A1 ::"GETNAME" TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM INVP.
