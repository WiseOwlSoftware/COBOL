      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_1-4
      *> rules: [2002-SR-14.7.1.2.1-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.1 SR4 (Elementary items). A refusal: the rule
      *> forbids line 32 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0828 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           EXIT METHOD.
       END METHOD M.
       END OBJECT.
       END CLASS C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE C ONLY.
       01 A USAGE OBJECT REFERENCE C.
       PROCEDURE DIVISION.
           INVOKE C "NEW" RETURNING R
           INVOKE R "M" USING A
           STOP RUN.
       END PROGRAM T.
