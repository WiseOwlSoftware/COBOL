      *>--- conformance-case
      *> id: 2002-GR-9_3_13-p4-2
      *> rules: [2002-GR-9.3.13-p4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.13 p4 (Objects). A refusal: the rule forbids line 33
      *> of the program below, and WiseOwl refuses it at 2002 with
      *> COBOL2240 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Box.
       END CLASS Box.
       IDENTIFICATION DIVISION.
       CLASS-ID. Box2.
       END CLASS Box2.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PIntf USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       PROCEDURE DIVISION.
       END INTERFACE PIntf.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECOND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Box2
           INTERFACE PIntf
           INTERFACE IBox AS "IBOX" EXPANDS PIntf USING Box2.
       PROCEDURE DIVISION.
           EXIT PROGRAM.
       END PROGRAM SECOND.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Box
           INTERFACE PIntf
           INTERFACE IBox AS "IBOX" EXPANDS PIntf USING Box.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINP.
