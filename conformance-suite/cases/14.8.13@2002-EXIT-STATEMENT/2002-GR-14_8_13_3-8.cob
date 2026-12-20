      *>--- conformance-case
      *> id: 2002-GR-14_8_13_3-8
      *> rules: [2002-GR-14.8.13.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.13.3 GR8 (EXIT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLEIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
       MAIN-PARA.
           COMPUTE R = X * 2
           DISPLAY "BEFORE EXIT"
           EXIT FUNCTION
           MOVE 9999 TO R
           DISPLAY "AFTER EXIT".
       END FUNCTION DOUBLEIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLEIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 21.
       01 RES PIC 9(4) VALUE 0.
       01  RES-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION DOUBLEIT(N) TO RES
           MOVE RES TO RES-E
           DISPLAY RES-E
           DISPLAY "BACK IN MAIN"
           STOP RUN.
       END PROGRAM MAINP.
