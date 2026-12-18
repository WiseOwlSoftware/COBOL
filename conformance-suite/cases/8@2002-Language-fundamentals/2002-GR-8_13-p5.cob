      *>--- conformance-case
      *> id: 2002-GR-8_13-p5
      *> rules: [2002-GR-8.13-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.13 p5 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: What mechanism (option or directive) does the
      *> implementor provide, and what does a program with a
      *> prototype/repository mismatch do in each setting? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * FUNCTION DEFINITION FIRST IN THE COMPILATION GROUP
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG PIC 9(4).
       01 RES PIC 9(4).
       PROCEDURE DIVISION USING ARG RETURNING RES.
           COMPUTE RES = ARG * 2
           GOBACK.
       END FUNCTION DOUBLER.
      * PROGRAM USING THE FUNCTION; NO DIFFERENCE TO FLAG
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 21.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLER (N) TO R
           DISPLAY R
           STOP RUN.
       END PROGRAM MAINPROG.
