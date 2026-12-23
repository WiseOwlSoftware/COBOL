      *>--- conformance-case
      *> id: 2014-GR-9_3_5_2-6-12
      *> rules: [2014-GR-9.3.5.2-6, 2014-GR-9.3.8.1.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.3.5.2 GR6; §2014:9.3.8.1.2 GR6 (Polymorphism). A
      *> refusal: the rule forbids line 28 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL0829 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 repair-r2 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. BA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC S9(3) SIGN LEADING SEPARATE.
       PROCEDURE DIVISION RETURNING P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS BA.
       IDENTIFICATION DIVISION.
       CLASS-ID. SB INHERITS FROM BA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC S9(3).
       PROCEDURE DIVISION RETURNING P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS SB.
