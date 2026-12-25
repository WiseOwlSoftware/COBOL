      *>--- conformance-case
      *> id: GR-12_3_8_4-12
      *> rules: [GR-12.3.8.4-12, 2014-GR-12.3.7.3-12,
      *>    2002-GR-12.2.7.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.4 GR12 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. REVERSE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-ARG PIC X(3).
       01 LS-RES PIC X(3).
       PROCEDURE DIVISION USING LS-ARG RETURNING LS-RES.
           MOVE "XYZ" TO LS-RES
           GOBACK.
       END FUNCTION REVERSE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION REVERSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-IN PIC X(3) VALUE "ABC".
       01 WS-OUT PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION REVERSE(WS-IN) TO WS-OUT
           DISPLAY WS-OUT
           STOP RUN.
       END PROGRAM MAINPROG.
