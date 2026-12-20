      *>--- conformance-case
      *> id: 2002-SR-8_4_5_6-p1
      *> rules: [2002-SR-8.4.5.6-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.6 p1 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
           COMPUTE R = X * 2
           GOBACK.
       END FUNCTION DOUBLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 21.
       01 W PIC 9(4).
       01  W-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLER (N) TO W
           MOVE W TO W-E
           DISPLAY W-E
           STOP RUN.
       END PROGRAM MAINP.
