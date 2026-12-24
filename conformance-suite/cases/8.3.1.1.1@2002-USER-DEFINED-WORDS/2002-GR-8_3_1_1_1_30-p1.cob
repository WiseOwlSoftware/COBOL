      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_30-p1
      *> rules: [2002-GR-8.3.1.1.1.30-p1, 2014-GR-8.3.1.1.1.30-p1,
      *>    GR-8.3.2.2.31-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1.30 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:8.3.2.2.31 is the same rule. Fails if a name does not
      *> identify its own function: 42 and 63 are then other numbers.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG1 PIC 9(4).
       01 RES  PIC 9(4).
       PROCEDURE DIVISION USING ARG1 RETURNING RES.
           COMPUTE RES = ARG1 * 2
           GOBACK.
       END FUNCTION DOUBLER.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRIPLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG1 PIC 9(4).
       01 RES  PIC 9(4).
       PROCEDURE DIVISION USING ARG1 RETURNING RES.
           COMPUTE RES = ARG1 * 3
           GOBACK.
       END FUNCTION TRIPLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLER
           FUNCTION TRIPLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 21.
       01 R PIC 9(4).
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLER(N) TO R
           MOVE R TO R-E
           DISPLAY R-E
           MOVE FUNCTION TRIPLER(N) TO R
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
       END PROGRAM MAINPROG.
