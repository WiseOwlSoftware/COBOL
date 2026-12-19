      *>--- conformance-case
      *> id: SR-11_5_3-1
      *> rules: [SR-11.5.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.5.3 SR1 (FUNCTION-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER AS "DOUBLER".
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN PIC 9(4).
       01 RESULT PIC 9(4).
       PROCEDURE DIVISION USING ARG-IN RETURNING RESULT.
           COMPUTE RESULT = ARG-IN * 2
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
       01 W-NUM PIC 9(4) VALUE 21.
       01 W-OUT PIC 9(4) VALUE ZERO.
       01  W-OUT-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLER(W-NUM) TO W-OUT
           MOVE W-OUT TO W-OUT-E
           DISPLAY W-OUT-E
           STOP RUN.
       END PROGRAM MAINPROG.
