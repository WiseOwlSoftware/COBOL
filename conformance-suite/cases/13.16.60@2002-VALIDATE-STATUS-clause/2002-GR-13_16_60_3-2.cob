      *>--- conformance-case
      *> id: 2002-GR-13_16_60_3-2
      *> rules: [2002-GR-13.16.60.3-2, 2014-GR-13.18.62.3-2,
      *>    GR-13.18.62.4-2, 2002-GR-13.16.60.3-1, GR-13.18.62.4-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.3 GR2 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A1 PIC 99.
          05 A2 PIC 99.
       01 STATS.
          05 S1 PIC X VALIDATE-STATUS IS "E" WHEN ERROR FOR A1.
          05 S2 PIC X VALIDATE-STATUS IS "V" WHEN NO ERROR FOR A2.
          05 S3 PIC X VALIDATE-STATUS IS "F" WHEN ERROR ON FORMAT
                 FOR A1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB25" TO REC (1:4)
           MOVE SPACE TO S1 S2 S3
           VALIDATE REC
           DISPLAY "S1=" S1
           DISPLAY "S2=" S2
           DISPLAY "S3=" S3
           STOP RUN.
