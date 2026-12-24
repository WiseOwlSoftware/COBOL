      *>--- conformance-case
      *> id: GR-14_9_25_4-8
      *> rules: [GR-14.9.25.4-8, 2014-GR-14.9.24.3-8]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.4 GR8 (MOVE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNMOVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH.
       01 F PIC X(8).
       PROCEDURE DIVISION.
           MOVE "HELLO" TO D
           DISPLAY "[" D "]"
           MOVE "AB" TO D
           DISPLAY "[" D "]"
           MOVE "XYZW" TO D
           MOVE D TO F
           DISPLAY "[" F "]"
           STOP RUN.
