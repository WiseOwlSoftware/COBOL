      *>--- conformance-case
      *> id: 2014-SR-14_2_2-12
      *> rules: [2014-SR-14.2.2-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.2.2 SR12 (Procedure division structure). A refusal:
      *> the rule forbids line 10 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL0001 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r15 by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-SR-14.2.2-12: format 3 in a function definition is
      *> refused
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S44F12.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "M".
       END METHOD M.
       END FUNCTION S44F12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S44F12M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION S44F12.
       PROCEDURE DIVISION.
           DISPLAY "R=" FUNCTION S44F12
           STOP RUN.
       END PROGRAM S44F12M.
