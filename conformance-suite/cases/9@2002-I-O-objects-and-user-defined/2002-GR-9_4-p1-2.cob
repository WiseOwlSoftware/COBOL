      *>--- conformance-case
      *> id: 2002-GR-9_4-p1-2
      *> rules: [2002-GR-9.4-p1, 2014-GR-9.4-p1, 2014-GR-10.2-p2,
      *>    2002-GR-10.1-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.4 p1 (I-O, objects, and user-defined functions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FACT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FACT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 M PIC 9(4).
       01 R PIC 9(9).
       PROCEDURE DIVISION USING M RETURNING R.
           IF M <= 1
               MOVE 1 TO R
           ELSE
               COMPUTE R = M * FUNCTION FACT (M - 1)
           END-IF
           GOBACK.
       END FUNCTION FACT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FACT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 6.
       01 R PIC 9(9).
       01 R-E PIC X(9).
       PROCEDURE DIVISION.
           MOVE FUNCTION FACT (N) TO R
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
       END PROGRAM MAINP.
