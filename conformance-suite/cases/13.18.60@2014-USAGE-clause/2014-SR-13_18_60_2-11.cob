      *>--- conformance-case
      *> id: 2014-SR-13_18_60_2-11
      *> rules: [2014-SR-13.18.60.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.2 SR11 (USAGE clause). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1976 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FPRO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 Z PIC X.
       PROCEDURE DIVISION RETURNING Z.
       M.
           GOBACK.
       END FUNCTION FPRO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USR11F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FPRO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FUNCTION-POINTER TO FPRO.
          88 F-NUL VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
