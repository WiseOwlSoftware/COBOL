      *>--- conformance-case
      *> id: 2002-GR-8_13-p5
      *> rules: [2002-GR-8.13-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.13 p5 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 8.13 p5: implementor shall provide a mechanism
      *> that allows the user to specify whether to flag differences in
      *> prototypes and definitions; what the text leaves to the
      *> implementor, which this test does not show: The rule leaves the
      *> mechanism (compiler option, directive) and its form wholly to
      *> the implementor; no program text can select or witness it. A
      *> test can show only that a matching definition and use compile
      *> and run; by scripts/spec/place_witnesses.py (kb/Work PB4995).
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
       01 R PIC 9(4) VALUE 0.
       01 E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLER (N) TO R
           MOVE R TO E
           DISPLAY E
           STOP RUN.
       END PROGRAM MAINPROG.
