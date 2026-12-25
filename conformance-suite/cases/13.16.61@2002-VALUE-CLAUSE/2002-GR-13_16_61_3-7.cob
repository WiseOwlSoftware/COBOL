      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-7
      *> rules: [GR-13.18.63.4-7, 2002-GR-13.16.61.3-7,
      *>    2014-GR-13.18.63.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.3 GR7 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.63.4 GR7 keeps the rule. Fails if JUSTIFIED moves
      *> the initial value to the right.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALJUST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-J PIC X(5) JUSTIFIED RIGHT VALUE "AB".
       PROCEDURE DIVISION.
           DISPLAY "[" WS-J "]".
           MOVE "AB" TO WS-J.
           DISPLAY "[" WS-J "]".
           STOP RUN.
