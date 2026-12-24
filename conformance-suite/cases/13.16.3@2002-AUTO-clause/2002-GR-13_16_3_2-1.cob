      *>--- conformance-case
      *> id: 2002-GR-13_16_3_2-1
      *> rules: [2002-GR-13.16.3.2-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.3.2 GR1 (AUTO clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Does the 2002 text define any outcome of group-level AUTO, a
      *> cursor auto-skip during an interactive ACCEPT, that a
      *> non-interactive program can observe through DISPLAYed output?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AUTOGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       01 WS-B PIC X(3) VALUE "XYZ".
       SCREEN SECTION.
       01 S-GROUP AUTO.
          05 LINE 1 COLUMN 1 PIC X(3) USING WS-A.
          05 LINE 2 COLUMN 1 PIC X(3) TO WS-B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "DEF" TO WS-A
           DISPLAY WS-A
           DISPLAY WS-B
           DISPLAY "AUTO GROUP OK"
           STOP RUN.
