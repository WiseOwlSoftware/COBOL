      *>--- conformance-case
      *> id: GR-14_8_2_3_3-L2_1
      *> rules: [GR-14.8.2.3.3-L2.1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.2.3.3 GRL2.1 (Elementary items). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ARG1 PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           CALL "SUBP" USING BY REFERENCE ARG1
           DISPLAY ARG1
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PRM PIC X(5).
       PROCEDURE DIVISION USING PRM.
           DISPLAY PRM
           MOVE "VWXYZ" TO PRM
           GOBACK.
       END PROGRAM SUBP.
