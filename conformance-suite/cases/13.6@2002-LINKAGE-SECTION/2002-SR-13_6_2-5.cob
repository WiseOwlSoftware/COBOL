      *>--- conformance-case
      *> id: 2002-SR-13_6_2-5
      *> rules: [2002-SR-13.6.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.6.2 SR5 (Linkage section). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2747 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ADDONE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PARM PIC 9(4).
       01 RES PIC 9(4).
       PROCEDURE DIVISION USING PARM RETURNING RES.
           ADD 1 TO PARM.
           COMPUTE RES = PARM + 1.
           GOBACK.
       END FUNCTION ADDONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ADDONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION ADDONE(N) TO R.
           DISPLAY R.
           STOP RUN.
       END PROGRAM MAINP.
