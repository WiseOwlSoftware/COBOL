      *>--- conformance-case
      *> id: 2002-GR-13_16_17_3-2
      *> rules: [2002-GR-13.16.17.3-2, 2014-GR-13.18.18.3-2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.17.3 GR2 (DESTINATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR2:
      *> if no default value is assigned, the actual content of the item
      *> is moved to identifier-1. Test DISPLAYs unedited numeric
      *> WS-NUM, which breaks the portability rule; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTGR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OUT PIC X(3) VALUE "ZZZ".
       01 WS-NUM PIC 9(2) VALUE 0.
       01 WS-ED  PIC Z9.
       01 WS-IN.
          05 IN-CODE PIC X(3) DESTINATION IS WS-OUT.
          05 IN-NUM  PIC 9(2) DESTINATION IS WS-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO IN-CODE
           MOVE 42 TO IN-NUM
           VALIDATE WS-IN
           DISPLAY WS-OUT
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
