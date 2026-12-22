      *>--- conformance-case
      *> id: 2014-GR-9_3_8_1_2-5
      *> rules: [2014-GR-9.3.8.1.2-5, 2014-SR-9.3.9-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.3.8.1.2 GR5 (Conformance for object orientation). A
      *> refusal: the rule forbids line 56 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL0829 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 repair-r1 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IF1.
       END INTERFACE IF1.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IF2.
       END INTERFACE IF2.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       CLASS-ID. ORCLASSA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IF1
           INTERFACE IF2
           CLASS C1
           .
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE C1.
       PROCEDURE DIVISION RETURNING L.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS ORCLASSA.
       IDENTIFICATION DIVISION.
       CLASS-ID. ORCLASSB INHERITS FROM ORCLASSA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ORCLASSA
           INTERFACE IF1
           INTERFACE IF2
           CLASS C1
           .
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING L.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS ORCLASSB.
