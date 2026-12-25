      *>--- conformance-case
      *> id: 2002-GR-13_16_16_3-2
      *> rules: [2002-GR-13.16.16.3-2, 2014-GR-13.18.17.3-2,
      *>    2014-GR-13.18.17.3-1, 2014-FMT-13.18.17.1, 2002-FMT-13.16.16.1, 2002-GR-13.16.17.3-2, 2014-GR-13.18.18.3-2,
      *>    2002-GR-13.16.16.3-1]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.16.3 GR2 (DEFAULT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: DISPLAY WS-OUT1/WS-OUT2 shows unedited
      *> numeric items. The values are right: invalid-on-format items
      *> take 999 and WS-DEF (555) per GR2; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OUT1 PIC 9(3) VALUE 0.
       01 WS-OUT2 PIC 9(3) VALUE 0.
       01 WS-DEF  PIC 9(3) VALUE 555.
       01 WS-E    PIC ZZ9.
       01 IN-REC.
          05 IN-A PIC 9(3) DESTINATION WS-OUT1 DEFAULT 999.
          05 IN-B PIC 9(3) DESTINATION WS-OUT2 DEFAULT WS-DEF.
       PROCEDURE DIVISION.
           MOVE "ABC777" TO IN-REC
           VALIDATE IN-REC
           MOVE WS-OUT1 TO WS-E
           DISPLAY WS-E
           MOVE WS-OUT2 TO WS-E
           DISPLAY WS-E
           MOVE "888XYZ" TO IN-REC
           VALIDATE IN-REC
           MOVE WS-OUT1 TO WS-E
           DISPLAY WS-E
           MOVE WS-OUT2 TO WS-E
           DISPLAY WS-E
           STOP RUN.
