      *>--- conformance-case
      *> id: 2002-SR-13_16_20_2-4-legal
      *> rules: [2002-SR-13.16.20.2-4, 2014-SR-13.18.22.2-4,
      *>    2002-FMT-13.14.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.20.2 SR4 (EXTERNAL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-GRP EXTERNAL.
          05 EXT-A PIC X(5).
          05 EXT-N PIC 9(3).
       01 EXT-ITEM PIC X(4) EXTERNAL.
       01  EXT-N-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE "HELLO" TO EXT-A
           MOVE 42 TO EXT-N
           MOVE "ABCD" TO EXT-ITEM
           DISPLAY EXT-A
           MOVE EXT-N TO EXT-N-E
           DISPLAY EXT-N-E
           DISPLAY EXT-ITEM
           STOP RUN.
