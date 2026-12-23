      *>--- conformance-case
      *> id: 2002-GR-14_7-p1
      *> rules: [2002-GR-14.7-p1, 2014-GR-14.8-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7 p1 (Procedure division). A refusal: the rule forbids
      *> line 22 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2470 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DBL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(4).
       01 R PIC 9(5).
       PROCEDURE DIVISION USING P RETURNING R.
           COMPUTE R = P * 2.
           GOBACK.
       END FUNCTION DBL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 21.
       01 B PIC X(4) VALUE "0021".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION DBL(B).
           STOP RUN.
       END PROGRAM MAIN.
