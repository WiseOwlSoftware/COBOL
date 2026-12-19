      *>--- conformance-case
      *> id: 2002-GR-8_13-p1
      *> rules: [2002-GR-8.13-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.13 p1 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLEIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG1 PIC 9(4).
       01 RES PIC 9(4).
       PROCEDURE DIVISION USING ARG1 RETURNING RES.
           COMPUTE RES = ARG1 * 2
           GOBACK.
       END FUNCTION DOUBLEIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLEIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4) VALUE 21.
       01 R PIC 9(4).
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLEIT(W) TO R
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
       END PROGRAM MAINPROG.
