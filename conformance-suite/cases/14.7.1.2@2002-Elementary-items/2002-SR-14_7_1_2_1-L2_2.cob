      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_1-L2_2
      *> rules: [2002-SR-14.7.1.2.1-L2.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.1 SRL2.2 (Elementary items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DBLFN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN PIC S9(3)V99 SIGN LEADING SEPARATE.
       01 RES    PIC S9(4)V99 SIGN LEADING SEPARATE.
       PROCEDURE DIVISION USING ARG-IN RETURNING RES.
           COMPUTE RES = ARG-IN * 2
           GOBACK.
       END FUNCTION DBLFN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DBLFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-ARG PIC S9(3)V99 SIGN LEADING SEPARATE VALUE -12.34.
       01 W-OUT PIC S9(4)V99 SIGN LEADING SEPARATE.
       PROCEDURE DIVISION.
           MOVE FUNCTION DBLFN(W-ARG) TO W-OUT
           DISPLAY W-OUT
           DISPLAY W-ARG
           STOP RUN.
       END PROGRAM MAINP.
