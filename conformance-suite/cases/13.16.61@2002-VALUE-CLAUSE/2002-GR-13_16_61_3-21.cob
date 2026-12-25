      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-21
      *> rules: [GR-13.18.63.4-26, 2002-GR-13.16.61.3-21,
      *>    2014-SR-13.18.63.2-28, 2014-GR-13.18.62.3-6,
      *>    2014-GR-13.18.63.3-21, 2014-GR-13.18.63.3-22,
      *>    2002-GR-13.16.60.3-6, GR-13.18.62.4-6,
      *>    2002-GR-13.16.61.3-20, GR-13.18.63.4-25]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.3 GR21 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> GR21: content validation entries take effect only if the
      *> internal indicator shows the item valid on format; 13.16.60
      *> GR6: a status item whose phrase does not take effect is
      *> INITIALIZEd; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      *> §2023:13.18.63.4 GR26 keeps the rule: AB is invalid on format,
      *> so the entry has no effect. Fails if S-CNT is E for it, or -
      *> for 05.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALCV21.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 N PIC 99.
             88 N-RANGE VALUES 10 THRU 20 ARE VALID.
       01 ST-REC.
          05 S-FMT PIC X
             VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT FOR N.
          05 S-CNT PIC X
             VALIDATE-STATUS IS "E" WHEN ERROR ON CONTENT FOR N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "15" TO IN-REC
           MOVE "--" TO ST-REC
           VALIDATE IN-REC
           DISPLAY "15 [" S-FMT S-CNT "]"
           MOVE "05" TO IN-REC
           MOVE "--" TO ST-REC
           VALIDATE IN-REC
           DISPLAY "05 [" S-FMT S-CNT "]"
           MOVE "AB" TO IN-REC
           MOVE "--" TO ST-REC
           VALIDATE IN-REC
           DISPLAY "AB [" S-FMT S-CNT "]"
           STOP RUN.
