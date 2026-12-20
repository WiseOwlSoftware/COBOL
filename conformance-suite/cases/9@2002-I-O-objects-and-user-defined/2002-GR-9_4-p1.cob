      *>--- conformance-case
      *> id: 2002-GR-9_4-p1
      *> rules: [2002-GR-9.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.4 p1 (I-O, objects, and user-defined functions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 FUNCTION-ID. TWICE.
000300 DATA DIVISION.
000400 LINKAGE SECTION.
000500 01 X-ARG PIC 9(4).
000600 01 X-RES PIC 9(4).
000700 PROCEDURE DIVISION USING X-ARG RETURNING X-RES.
000800     COMPUTE X-RES = X-ARG * 2.
000900     GOBACK.
001000 END FUNCTION TWICE.
001100 IDENTIFICATION DIVISION.
001200 PROGRAM-ID. MAINPROG.
001300 ENVIRONMENT DIVISION.
001400 CONFIGURATION SECTION.
001500 REPOSITORY.
001600     FUNCTION TWICE.
001700 DATA DIVISION.
001800 WORKING-STORAGE SECTION.
001900 01 N PIC 9(4) VALUE 21.
002000 01 R PIC 9(4).
       01  R-E PIC ZZZ9.
002100 PROCEDURE DIVISION.
002200     MOVE FUNCTION TWICE(N) TO R.
           MOVE R TO R-E
002300     DISPLAY R-E.
002400     STOP RUN.
002500 END PROGRAM MAINPROG.
