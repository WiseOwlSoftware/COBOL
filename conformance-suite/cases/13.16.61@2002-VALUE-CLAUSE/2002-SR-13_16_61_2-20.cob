      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-20
      *> rules: [2002-SR-13.16.61.2-20, 2014-GR-13.16.3-4,
      *>    2014-SR-13.18.63.2-7, 2014-SR-13.18.63.2-23,
      *>    2014-SR-13.18.63.2-30, 2014-SR-13.18.63.2-32,
      *>    2014-SR-13.18.63.2-31, 2002-GR-13.14.3-4, GR-13.16.4-4, 2002-SR-13.16.61.2-7,
      *>    SR-13.18.63.3-17]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR20 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMT25.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9.
          88 VALUE 1 THRU 5 IS VALID.
       01 WS-B PIC 9.
          88 VALUES 7 THROUGH 9 ARE INVALID.
       01 SA PIC X
          VALIDATE-STATUS IS "E" WHEN ERROR FOR WS-A
          VALIDATE-STATUS IS "K" WHEN NO ERROR FOR WS-A.
       01 SB PIC X
          VALIDATE-STATUS IS "E" WHEN ERROR FOR WS-B
          VALIDATE-STATUS IS "K" WHEN NO ERROR FOR WS-B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 3 TO WS-A
           VALIDATE WS-A
           DISPLAY "A3 " SA
           MOVE 7 TO WS-A
           VALIDATE WS-A
           DISPLAY "A7 " SA
           MOVE 3 TO WS-B
           VALIDATE WS-B
           DISPLAY "B3 " SB
           MOVE 8 TO WS-B
           VALIDATE WS-B
           DISPLAY "B8 " SB
           STOP RUN.
