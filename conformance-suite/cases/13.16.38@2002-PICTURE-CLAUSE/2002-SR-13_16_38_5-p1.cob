      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-p1
      *> rules: [SR-13.18.40.6-p1, 2002-SR-13.16.38.5-p1,
      *>    2014-SR-13.18.40.5-p6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.5 p1 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.40.6 p1: a pair with an x in Table 10 is allowed
      *> where no other rule restricts it: Z and comma before Z, then 9
      *> and the period; the floating currency symbol before 9 and
      *> before the trailing sign. Fails if such a picture is refused or
      *> edits otherwise.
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
