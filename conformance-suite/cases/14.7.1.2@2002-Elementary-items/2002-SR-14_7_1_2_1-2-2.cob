      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_1-2-2
      *> rules: [2002-SR-14.7.1.2.1-2, 2014-SR-14.8.1.2.1-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.1 SR2 (Elementary items). A refusal: the rule
      *> forbids line 46 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2470 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IA.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE IA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IB.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE IB.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 UF-O USAGE OBJECT REFERENCE IB.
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
           INTERFACE IA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A USAGE OBJECT REFERENCE IA.
       01 R PIC X(4).
       PROCEDURE DIVISION.
           SET W-A TO NULL
           MOVE FUNCTION UF(W-A) TO R
           DISPLAY R
           STOP RUN.
       END PROGRAM MAINP.
