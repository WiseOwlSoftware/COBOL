      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_2-2-2
      *> rules: [2002-GR-9.3.7.1.2-2, 2014-GR-9.3.8.1.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.7.1.2 GR2 (Conformance for object orientation). A
      *> refusal: the rule forbids line 55 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL0841 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2002 w1 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS CA.
       IDENTIFICATION DIVISION.
       CLASS-ID. CB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS CB.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. J1.
       PROCEDURE DIVISION.
       END INTERFACE J1.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. J2.
       PROCEDURE DIVISION.
       END INTERFACE J2.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CA
           CLASS CB
           INTERFACE J1
           INTERFACE J2.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING P.
       END METHOD TAKE.
       END INTERFACE IT.
       IDENTIFICATION DIVISION.
       CLASS-ID. IMPL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS CA
           CLASS CB
           INTERFACE J1
           INTERFACE J2
           INTERFACE IT.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE CA.
       PROCEDURE DIVISION USING P.
       END METHOD TAKE.
       END OBJECT.
       END CLASS IMPL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINP.
