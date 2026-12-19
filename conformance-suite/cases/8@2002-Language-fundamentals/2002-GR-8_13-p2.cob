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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Repository holds 'the manner of receiving parameters (by
      *> reference or by value)'; BY VALUE X is a copy, so N stays 21
      *> while BUMP returns 22; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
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
       01 RES PIC 9(4) VALUE 0.
       01 E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION BUMP(N) TO RES
           MOVE RES TO E
           DISPLAY E
           MOVE N TO E
           DISPLAY E
           STOP RUN.
       END PROGRAM MAINP.
