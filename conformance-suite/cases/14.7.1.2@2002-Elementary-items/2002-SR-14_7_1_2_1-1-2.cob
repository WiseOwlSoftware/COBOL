      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_1-1-2
      *> rules: [2002-SR-14.7.1.2.1-1, 2014-SR-14.8.1.2.1-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.1 SR1 (Elementary items). A refusal: the rule
      *> forbids line 28 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2470 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 UF-O USAGE OBJECT REFERENCE.
       01 UF-R PIC X(4).
       PROCEDURE DIVISION USING UF-O RETURNING UF-R.
           MOVE "OK" TO UF-R
           GOBACK.
       END FUNCTION UF.
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           FUNCTION UF.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 R PIC X(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION UF(A) TO R
           DISPLAY R.
       END METHOD M.
       END OBJECT.
       END CLASS C.
