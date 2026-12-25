      *>--- conformance-case
      *> id: 2002-GR-13_16_17_3-4
      *> rules: [2002-GR-13.16.17.3-4, 2014-GR-13.18.18.3-4,
      *>    GR-13.18.17.4-4, 2014-GR-13.18.17.3-4,
      *>    2002-GR-13.16.16.3-4, 2002-FMT-13.16.17.1,
      *>    2014-FMT-13.18.18.1, GR-13.18.18.4-4]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.17.3 GR4 (DESTINATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: the test DISPLAYs OUT-NUM, an unedited
      *> numeric item (PIC 9(3)), twice; its device form is the
      *> implementor's. GR4: DEFAULT NONE leaves identifier-1 unchanged;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTDFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT-NUM PIC 9(3) VALUE 123.
       01 OUT-ED PIC ZZ9.
       01 IN-REC.
          05 IN-NUM PIC 9(3) DESTINATION OUT-NUM DEFAULT NONE.
       PROCEDURE DIVISION.
           MOVE "ABC" TO IN-REC
           VALIDATE IN-REC
           MOVE OUT-NUM TO OUT-ED
           DISPLAY OUT-ED
           MOVE "456" TO IN-REC
           VALIDATE IN-REC
           MOVE OUT-NUM TO OUT-ED
           DISPLAY OUT-ED
           STOP RUN.
