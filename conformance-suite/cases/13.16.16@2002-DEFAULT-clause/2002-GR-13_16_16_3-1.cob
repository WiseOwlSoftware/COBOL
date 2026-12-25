      *>--- conformance-case
      *> id: 2002-GR-13_16_16_3-1
      *> rules: [2002-GR-13.16.16.3-1, GR-13.18.17.4-1,
      *>    2014-GR-13.18.17.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.16.3 GR1 (DEFAULT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-A PIC X(3) DEFAULT "ABC".
       01 WS-B PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO WS-A
           VALIDATE WS-REC
           DISPLAY "[" WS-A "]"
           MOVE "XYZ" TO WS-B
           MOVE WS-A TO WS-B
           DISPLAY "[" WS-B "]"
           STOP RUN.
