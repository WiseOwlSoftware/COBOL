      *>--- conformance-case
      *> id: 2002-GR-11_4_3-1-2
      *> rules: [2002-GR-11.4.3-1, 2014-GR-11.5.3-1, GR-11.5.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The same rule at the other editions: 2014 11.5.3 GR1, 2023
      *> 11.5.4 GR1.
      *> §2002:11.4.3 GR1 (FUNCTION-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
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
           FUNCTION TWICE AS "DBLEXT".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NUM PIC 9(4) VALUE 21.
       01 W-RES PIC 9(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION TWICE (W-NUM) TO W-RES
           DISPLAY W-RES
           STOP RUN.
       END PROGRAM MAINPROG.
