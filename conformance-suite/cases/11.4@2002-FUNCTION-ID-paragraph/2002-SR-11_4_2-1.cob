      *>--- conformance-case
      *> id: 2002-SR-11_4_2-1
      *> rules: [2002-SR-11.4.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.4.2 SR1 (FUNCTION-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER AS "DOUBLER".
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG1 PIC 9(4).
       01 RES  PIC 9(4).
       PROCEDURE DIVISION USING ARG1 RETURNING RES.
           COMPUTE RES = ARG1 * 2
           GOBACK.
       END FUNCTION DOUBLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 21.
       01 WS-R PIC 9(4).
       01  WS-R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLER(WS-N) TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
       END PROGRAM MAINPROG.
