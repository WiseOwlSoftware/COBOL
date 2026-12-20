      *>--- conformance-case
      *> id: 2002-GR-8_6_5-p5
      *> rules: [2002-GR-8.6.5-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.5 p5 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FACT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FACT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 M PIC 9(4).
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(8).
       PROCEDURE DIVISION USING N RETURNING R.
           IF N = 0
               MOVE 1 TO R
           ELSE
               SUBTRACT 1 FROM N GIVING M
               COMPUTE R = N * FUNCTION FACT(M)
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
       01 X PIC 9(4) VALUE 5.
       01 Y PIC 9(8).
       01  Y-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION FACT(X) TO Y
           MOVE Y TO Y-E
           DISPLAY Y-E
           STOP RUN.
       END PROGRAM MAINP.
