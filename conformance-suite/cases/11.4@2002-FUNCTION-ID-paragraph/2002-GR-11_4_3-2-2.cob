      *>--- conformance-case
      *> id: 2002-GR-11_4_3-2-2
      *> rules: [2002-GR-11.4.3-2, 2014-GR-8.3.1.1.1-L2.1,
      *>    2014-GR-11.5.3-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.4.3 GR2 (FUNCTION-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DPROTO AS "EXTD" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN  PIC 9(3).
       01 ARG-OUT PIC 9(3).
       PROCEDURE DIVISION USING ARG-IN RETURNING ARG-OUT.
       END FUNCTION DPROTO.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER AS "EXTD".
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN  PIC 9(3).
       01 ARG-OUT PIC 9(3).
       PROCEDURE DIVISION USING ARG-IN RETURNING ARG-OUT.
           COMPUTE ARG-OUT = ARG-IN * 2
           GOBACK.
       END FUNCTION DOUBLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DPROTO AS "EXTD".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-IN  PIC 9(3) VALUE 21.
       01 W-OUT PIC 9(3) VALUE ZERO.
       PROCEDURE DIVISION.
           MOVE DPROTO(W-IN) TO W-OUT
           DISPLAY W-OUT
           STOP RUN.
       END PROGRAM MAINPROG.
