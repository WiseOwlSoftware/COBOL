      *>--- conformance-case
      *> id: 2014-SR-14_9_13_2-5
      *> rules: [2014-SR-14.9.13.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.13.2 SR5 (EXIT statement). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL4211 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYERR
           CLASS OTHERC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E USAGE OBJECT REFERENCE MYERR.
       01 O USAGE OBJECT REFERENCE OTHERC.
       PROCEDURE DIVISION RAISING MYERR.
       MAIN.
           EXIT PROGRAM RAISING O.
       END PROGRAM EXM.
       IDENTIFICATION DIVISION.
       CLASS-ID. MYERR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS MYERR.
       IDENTIFICATION DIVISION.
       CLASS-ID. OTHERC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS OTHERC.
