      *>--- conformance-case
      *> id: 2002-GR-13_16_16_3-4
      *> rules: [2002-GR-13.16.16.3-4, 2014-GR-13.18.17.3-4,
      *>    2014-FMT-13.18.17.1, 2002-FMT-13.16.16.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.16.3 GR4 (DEFAULT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFNONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-IN.
           05  IN-FLD  PIC X(5) DEFAULT NONE
                       DESTINATION WS-DEST.
       01  WS-DEST     PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO IN-FLD
           VALIDATE WS-IN
           DISPLAY "[" WS-DEST "]"
           MOVE "HELLO" TO IN-FLD
           VALIDATE WS-IN
           DISPLAY "[" WS-DEST "]"
           STOP RUN.
