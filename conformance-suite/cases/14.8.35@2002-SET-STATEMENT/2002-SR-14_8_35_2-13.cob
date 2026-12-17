      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-13
      *> rules: [2002-SR-14.8.35.2-13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR13 (SET statement). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0867 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Cls.
       END CLASS Cls.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Prog.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Cls.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Ref USAGE OBJECT REFERENCE Cls.
       PROCEDURE DIVISION.
           SET Ref TO Cls.
           STOP RUN.
       END PROGRAM Prog.
