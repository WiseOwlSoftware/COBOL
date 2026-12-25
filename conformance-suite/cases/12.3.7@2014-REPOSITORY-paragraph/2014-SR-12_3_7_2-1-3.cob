      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-1-3
      *> rules: [2014-SR-12.3.7.2-1, 2002-SR-12.2.7.2-1, SR-12.3.8.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_3_7_2-1-3-control
      *> source-format: fixed
      *>---
      *> §2014:12.3.7.2 SR1 (REPOSITORY paragraph). A refusal: the rule
      *> forbids line 38 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1761 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021SUB1 IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM S021SUB1.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021C2 AS "TWO".
       END CLASS S021C2.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S021IF.
       END INTERFACE S021IF.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021CTR INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 7 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS S021CTR.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S021FN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION S021FN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S021CTR
<<         CLASS S021CTR AS "TWO".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM S021D.
