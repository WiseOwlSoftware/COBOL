      *>--- conformance-case
      *> id: GR-8_5_4-3
      *> rules: [GR-8.5.4-3, GR-8.5.4-p1, 2014-GR-8.5.4-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.5.4 GR3 (Data description and representation). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. SHOWIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X ANY LENGTH.
       01 R PIC 9.
       PROCEDURE DIVISION USING P RETURNING R.
           DISPLAY "[" P "]"
           MOVE 1 TO R
           GOBACK.
       END FUNCTION SHOWIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION SHOWIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION SHOWIT("") TO N
           MOVE N TO N-E
           DISPLAY N-E
           MOVE FUNCTION SHOWIT("ABC") TO N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
       END PROGRAM MAINPROG.
