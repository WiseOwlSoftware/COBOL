      *>--- conformance-case
      *> id: 2002-GR-13_16_29_3-1
      *> rules: [2002-GR-13.16.29.3-1, 2014-GR-13.18.31.3-1,
      *>    2014-FMT-13.18.31.1, GR-13.18.31.4-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.29.3 GR1 (INVALID clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 13.16.60.3 GR6: if neither ERROR nor NO ERROR phrase takes
      *> effect, the item is initialized by an implicit INITIALIZE; PIC
      *> X becomes a space, not 'N'; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-A PIC 99 INVALID WHEN WS-A > 50.
       01 WS-FLAGS.
          05 WS-F PIC X VALIDATE-STATUS IS "E" WHEN ERROR FOR WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "N" TO WS-F
           MOVE 75 TO WS-A
           DISPLAY "[" WS-F "]"
           VALIDATE WS-REC
           DISPLAY "[" WS-F "]"
           MOVE "N" TO WS-F
           MOVE 25 TO WS-A
           VALIDATE WS-REC
           DISPLAY "[" WS-F "]"
           STOP RUN.
