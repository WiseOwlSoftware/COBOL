      *>--- conformance-case
      *> id: 2002-GR-8_13-p2
      *> rules: [2002-GR-8.13-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.13 p2 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE X RETURNING R.
           ADD 1 TO X
           MOVE X TO R
           GOBACK.
       END FUNCTION BUMP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION BUMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 21.
       01 RES PIC 9(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION BUMP(N) TO RES
           DISPLAY RES
           DISPLAY N
           STOP RUN.
       END PROGRAM MAINP.
