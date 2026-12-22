      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-6
      *> rules: [2014-SR-12.3.7.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.2 SR6 (REPOSITORY paragraph). A refusal: the rule
      *> forbids line 22 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5962 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. REALC INHERITS BASE.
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
       END CLASS REALC.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. REALI.
       END INTERFACE REALI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021Q.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS REALC AS "NOSUCH".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S021Q.
