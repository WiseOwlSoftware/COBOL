      *>--- conformance-case
      *> id: 2002-SR-12_2_7_2-2
      *> rules: [2002-SR-12.2.7.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.7.2 SR2 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER AS "DOUBLER".
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG PIC 9(4).
       01 RES PIC 9(4).
       PROCEDURE DIVISION USING ARG RETURNING RES.
           COMPUTE RES = ARG * 2
           GOBACK.
       END FUNCTION DOUBLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLER AS "DOUBLER".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9(4) VALUE 21.
       01 W-R PIC 9(4) VALUE 0.
       01  W-R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLER (W-N) TO W-R
           MOVE W-R TO W-R-E
           DISPLAY W-R-E
           STOP RUN.
       END PROGRAM MAINPROG.
