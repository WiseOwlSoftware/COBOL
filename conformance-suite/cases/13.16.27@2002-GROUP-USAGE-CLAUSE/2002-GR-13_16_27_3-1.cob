      *>--- conformance-case
      *> id: 2002-GR-13_16_27_3-1
      *> rules: [2002-GR-13.16.27.3-1, 2014-GR-8.5.2-p2,
      *>    2014-FMT-13.16.1, 2014-GR-13.18.29.3-1,
      *>    2014-SR-13.18.29.2-2, 2014-FMT-13.18.29.1,
      *>    2002-GR-8.5.2-p2, 2002-FMT-13.16.27.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.27.3 GR1 (GROUP-USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> GR1 b): "a bit group is treated as though it were an elementary
      *> data item of usage bit and class and category boolean": its
      *> MOVE and its relation take the three booleans.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BG GROUP-USAGE IS BIT.
           05  B1 PIC 1 USAGE BIT VALUE B"1".
           05  B2 PIC 1 USAGE BIT VALUE B"0".
           05  B3 PIC 1 USAGE BIT VALUE B"1".
       01  D3 PIC 1(3) USAGE DISPLAY.
       01  X3 PIC X(3).
       PROCEDURE DIVISION.
           MOVE BG TO D3
           MOVE D3 TO X3
           DISPLAY X3
           IF BG = B"101"
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF
           STOP RUN.
