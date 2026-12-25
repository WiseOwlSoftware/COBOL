      *>--- conformance-case
      *> id: 2002-GR-13_16_17_3-1
      *> rules: [2002-GR-13.16.17.3-1, 2014-GR-13.18.18.3-1,
      *>    GR-13.18.18.4-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.17.3 GR1 (DESTINATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 14.5.9: same-entry sender/receiver with no specific rule is
      *> undefined (B.2 item 36b). MOVE IN-NUM TO IN-NUM has none, so
      *> IN-NUM before VALIDATE is not fixed; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-OUT          PIC X(3) VALUE "000".
       01  WS-TMP          PIC X(3) VALUE "AAA".
       01  WS-IN.
           05  IN-NUM      PIC 9(3) DESTINATION IS WS-OUT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "123" TO WS-IN
           MOVE IN-NUM TO WS-TMP
           DISPLAY WS-OUT
           VALIDATE WS-IN
           DISPLAY WS-OUT
           MOVE "456" TO WS-IN
           DISPLAY WS-OUT
           VALIDATE WS-IN
           DISPLAY WS-OUT
           STOP RUN.
