      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-p1
      *> rules: [2002-SR-13.16.38.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.5 p1 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICPREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-E1 PIC ZZ,ZZ9.99.
       01 WS-E2 PIC $$$9.99-.
       01 WS-N  PIC S9(4)V99 VALUE -12.5.
       PROCEDURE DIVISION.
           MOVE 1234.5 TO WS-E1
           DISPLAY "[" WS-E1 "]"
           MOVE WS-N TO WS-E2
           DISPLAY "[" WS-E2 "]"
           STOP RUN.
