      *>--- conformance-case
      *> id: 2002-GR-8_5_2_9-4
      *> rules: [2002-GR-8.5.2.9-4, 2014-GR-8.5.2.10-4]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:8.5.2.9 GR4 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: LINAGE-COUNTER is of
      *> category numeric (8.5.2.9 GR4); the test DISPLAYs W-NUM, an
      *> unedited numeric item, whose device form ISO 14.9.11.4 GR1
      *> leaves to the implementor; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "LINOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT LINAGE IS 10 LINES.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  W-NUM PIC 99 VALUE 0.
       01  W-ED  PIC Z9.
       01  W-ED2 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT
           COMPUTE W-NUM = LINAGE-COUNTER + 5
           MOVE W-NUM TO W-ED2
           MOVE LINAGE-COUNTER TO W-ED
           DISPLAY W-ED2
           DISPLAY W-ED
           CLOSE PRT
           STOP RUN.
