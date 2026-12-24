      *>--- conformance-case
      *> id: 2014-GR-13_18_17_3-4
      *> rules: [2014-GR-13.18.17.3-4]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.17.3 GR4 (DEFAULT clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> DEFAULT NONE drops the DESTINATION for an elementary item
      *> invalid on format, not for a group holding one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DFNONEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC X(4) VALUE "----".
       01 D2 PIC 99 VALUE 55.
       01 IN1.
          05 G DEFAULT NONE DESTINATION D1.
             10 GA PIC XX.
             10 GB PIC 99.
       01 IN2.
          05 E PIC 99 DEFAULT NONE DESTINATION D2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "abXY" TO IN1
           MOVE "XY" TO IN2
           VALIDATE IN1
           VALIDATE IN2
           DISPLAY "[" D1 "][" D2 "]"
           STOP RUN.
