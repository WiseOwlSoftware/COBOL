      *>--- conformance-case
      *> id: 2002-GR-11_4_3-2
      *> rules: [2002-GR-11.4.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.4.3 GR2 (FUNCTION-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLE-IT AS "DBLEXT".
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN PIC 9(4).
       01 RES PIC 9(4).
       PROCEDURE DIVISION USING ARG-IN RETURNING RES.
           COMPUTE RES = ARG-IN * 2
           GOBACK.
       END FUNCTION DOUBLE-IT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLE-IT AS "DBLEXT".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NUM PIC 9(4) VALUE 21.
       01 W-RES PIC 9(4).
       01  W-RES-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLE-IT (W-NUM) TO W-RES
           MOVE W-RES TO W-RES-E
           DISPLAY W-RES-E
           STOP RUN.
       END PROGRAM MAINPROG.
