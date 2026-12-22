      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-2
      *> rules: [2002-SR-14.7.2.2-2, 2014-SR-14.8.2.2-2,
      *>    2014-GR-9.3.6-L3.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.2 SR2 (Returning items). A refusal: the rule
      *> forbids line 30 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0828 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING LS-R.
           INVOKE SELF "NEW" RETURNING LS-R.
       END METHOD MAKE.
       END FACTORY.
       END CLASS C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R-F USAGE OBJECT REFERENCE FACTORY OF C.
       01 R-O USAGE OBJECT REFERENCE C.
       PROCEDURE DIVISION.
           INVOKE C "MAKE" RETURNING R-F.
           STOP RUN.
       END PROGRAM MAIN.
