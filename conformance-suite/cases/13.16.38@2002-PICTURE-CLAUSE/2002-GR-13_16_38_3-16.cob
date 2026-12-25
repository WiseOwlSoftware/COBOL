      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-16
      *> rules: [2002-GR-13.16.38.3-16, 2014-DOC-A.4.8-8,
      *>    2014-GR-13.18.40.3-16, 2014-FMT-13.18.40.1,
      *>    2002-FMT-13.16.38.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR16 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> GR16: "The number of character positions in the item is
      *> specified by integer-1." The test DISPLAYs WS-LEN, an unedited
      *> numeric item, which breaks the portability rule; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICSIZE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LOC   PIC +Z(4)9.99 LOCALE SIZE 20.
       01 WS-PLAIN PIC +Z(4)9.99.
       01 WS-LEN   PIC 99.
       01 WS-OUT   PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH(WS-LOC) TO WS-LEN
           MOVE WS-LEN TO WS-OUT
           DISPLAY WS-OUT
           MOVE FUNCTION LENGTH(WS-PLAIN) TO WS-LEN
           MOVE WS-LEN TO WS-OUT
           DISPLAY WS-OUT
           STOP RUN.
