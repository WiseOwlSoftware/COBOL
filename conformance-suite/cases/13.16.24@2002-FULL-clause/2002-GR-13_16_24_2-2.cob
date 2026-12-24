      *>--- conformance-case
      *> id: 2002-GR-13_16_24_2-2
      *> rules: [2002-GR-13.16.24.2-2]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.24.2 GR2 (FULL clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> With no operator input, what observable result does the 2002
      *> text fix for FULL in effect during ACCEPT, e.g. when the
      *> operator leaves the item partly filled? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FULLTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ABCDE".
       01 WS-FLAG PIC 9 VALUE 0.
       01 RESULT-GAP PIC X(60) VALUE ALL "*".
       SCREEN SECTION.
       01 SCR.
          05 S-NAME LINE 1 COLUMN 1 PIC X(5) USING WS-NAME FULL.
       PROCEDURE DIVISION.
           IF WS-FLAG = 1
              ACCEPT SCR
           END-IF
           DISPLAY RESULT-GAP
           DISPLAY WS-NAME
           DISPLAY RESULT-GAP
           DISPLAY "DONE"
           STOP RUN.
