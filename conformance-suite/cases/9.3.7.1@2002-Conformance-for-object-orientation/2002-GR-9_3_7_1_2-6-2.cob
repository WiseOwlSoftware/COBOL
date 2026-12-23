      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_2-6-2
      *> rules: [2002-GR-9.3.7.1.2-6, 2014-GR-9.3.8.1.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.7.1.2 GR6 (Conformance for object orientation). A
      *> refusal: the rule forbids line 22 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL0841 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2002 w1 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IQ.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC S9(3) SIGN LEADING SEPARATE.
       PROCEDURE DIVISION RETURNING R.
       END METHOD M.
       END INTERFACE IQ.
       IDENTIFICATION DIVISION.
       CLASS-ID. CQ INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IQ.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IQ.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC S9(3).
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "M CALLED"
           GOBACK.
       END METHOD M.
       END OBJECT.
       END CLASS CQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CQ
           INTERFACE IQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE IQ.
       PROCEDURE DIVISION.
           INVOKE CQ "NEW" RETURNING O
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINP.
