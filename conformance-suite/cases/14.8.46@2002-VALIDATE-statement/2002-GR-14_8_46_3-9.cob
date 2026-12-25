      *>--- conformance-case
      *> id: 2002-GR-14_8_46_3-9
      *> rules: [2002-GR-14.8.46.3-9, 2002-GR-14.8.46.3-2]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:14.8.46.3 GR9 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR9
      *> forbids identifier-1 to contain or overlap a DESTINATION item.
      *> OUT-NUM lies outside IN-REC, so the form is permitted, but the
      *> test DISPLAYs unedited numeric OUT-NUM; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALDEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT-NUM PIC 9(5) VALUE ZERO.
       01 OUT-ED PIC Z(4)9.
       01 IN-REC.
          05 IN-NUM PIC 9(3) DESTINATION OUT-NUM.
       PROCEDURE DIVISION.
           MOVE "042" TO IN-REC
           MOVE OUT-NUM TO OUT-ED
           DISPLAY OUT-ED
           VALIDATE IN-REC
           MOVE OUT-NUM TO OUT-ED
           DISPLAY OUT-ED
           STOP RUN.
