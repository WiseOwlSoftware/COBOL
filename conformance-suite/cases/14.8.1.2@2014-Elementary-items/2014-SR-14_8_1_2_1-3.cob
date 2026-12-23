      *>--- conformance-case
      *> id: 2014-SR-14_8_1_2_1-3
      *> rules: [2014-SR-14.8.1.2.1-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.8.1.2.1 SR3 (Elementary items). A refusal: the rule
      *> forbids line 43 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2470 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-SR-14.8.1.2.1-3: by reference, descriptions
      *> differing in FACTORY only are refused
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
           MOVE "OK" TO UF-R
           GOBACK.
       END FUNCTION UF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FACTMIS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UF
           CLASS CA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A USAGE OBJECT REFERENCE FACTORY OF CA.
       01 R PIC X(4).
       PROCEDURE DIVISION.
           SET W-A TO NULL
           MOVE FUNCTION UF(W-A) TO R
           DISPLAY R
           STOP RUN.
       END PROGRAM FACTMIS.
