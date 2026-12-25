      *>--- conformance-case
      *> id: 2014-GR-7_2_3_3-10
      *> rules: [2014-GR-7.2.3.3-10, 2014-FMT-7.2.3.1,
      *>    2002-GR-7.1.3.3-10, 2002-FMT-7.1.3.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2014:7.2.3.3 GR10 (REPLACE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       REPLACE ==G2N== BY ==3==.
       01 S-A PIC X(G2N).
       REPLACE OFF.
       PROCEDURE DIVISION.
       MOVE "ABCDEF" TO S-A
       DISPLAY "A=[" S-A "]"
       STOP RUN.
