      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-20
      *> rules: [2002-GR-14.8.1.3-20]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:14.8.1.3 GR20 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR20: entered data shall be consistent with the
      *> PICTURE clause; NUMVAL/NUMVAL-C acceptability. The test never
      *> executes ACCEPT, so its output comes only from NUMVAL and
      *> NUMVAL-C; what the text leaves to the implementor, which this
      *> test does not show: "It is implementor-defined when the entered
      *> data is verified. It is implementor-defined whether
      *> inconsistent data causes the EC-DATA-INCOMPATIBLE exception
      *> condition to exist or whether the system indicates an error"
      *> until consistent data. Screen ACCEPT also needs operator input
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR20ACC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG    PIC 9 VALUE 0.
       01 WS-NUM     PIC 9(3)V99 VALUE ZERO.
       01 WS-ED      PIC ZZ9.99 VALUE ZERO.
       SCREEN SECTION.
       01 S-FORM.
          05 LINE 1 COLUMN 1 PIC 9(3)V99 USING WS-NUM.
          05 LINE 2 COLUMN 1 PIC ZZ9.99 USING WS-ED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
               ACCEPT S-FORM
           END-IF
           DISPLAY "ACCEPTED"
           STOP RUN.
