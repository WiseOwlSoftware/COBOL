      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_1-3-2
      *> rules: [2002-SR-14.7.1.2.1-3, 2014-SR-14.8.1.2.1-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.1 SR3 (Elementary items). A refusal: the rule
      *> forbids line 57 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2470 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CA INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS CA.
       IDENTIFICATION DIVISION.
       CLASS-ID. CB INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS CB.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 UF-O USAGE OBJECT REFERENCE CA.
       01 UF-R PIC X(4).
       PROCEDURE DIVISION USING UF-O RETURNING UF-R.
           IF UF-O = NULL MOVE "NULL" TO UF-R
           ELSE MOVE "OBJ " TO UF-R
           END-IF
           GOBACK.
       END FUNCTION UF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UF
           CLASS CA
           CLASS CB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A USAGE OBJECT REFERENCE CB.
       01 R PIC X(4).
       PROCEDURE DIVISION.
           SET W-A TO NULL
           MOVE FUNCTION UF(W-A) TO R
           DISPLAY R
           STOP RUN.
       END PROGRAM MAINP.
