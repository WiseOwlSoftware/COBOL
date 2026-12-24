      *>--- conformance-case
      *> id: 2002-GR-13_16_6_2-2
      *> rules: [2002-GR-13.16.6.2-2]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.6.2 GR2 (BELL clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> GR2: "A BELL clause specified at the group level applies to
      *> each elementary screen item in that group." Its only effect is
      *> an audio tone during a DISPLAY screen statement; what the text
      *> leaves to the implementor, which this test does not show: B.3:
      *> "The rendition of the ... attributes specified by the following
      *> clauses is dependent upon a terminal device capable of
      *> supporting them: ... BELL". The screen section also depends on
      *> processor functionality. No DISPLAYed line shows the tone
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-2); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BELLGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME   PIC X(3) VALUE "ABC".
       01  WS-CODE   PIC 9(2) VALUE 42.
       SCREEN SECTION.
       01  BELL-SCREEN BELL.
           05  LINE 1 COLUMN 1 VALUE "NAME:".
           05  LINE 1 COLUMN 7 PIC X(3) FROM WS-NAME.
           05  LINE 2 COLUMN 1 VALUE "CODE:".
           05  LINE 2 COLUMN 7 PIC 9(2) FROM WS-CODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-NAME
           DISPLAY "BELL GROUP OK"
           STOP RUN.
