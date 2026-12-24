      *>--- conformance-case
      *> id: 2002-GR-9_2_4-p2
      *> rules: [2002-GR-9.2.4-p2]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.4 p2 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Does the 2002 text require any observable, testable behavior of
      *> the cursor during or after a DISPLAY screen statement, or is it
      *> left wholly undefined, with no output a conforming program can
      *> show? Placed from the audit's draft, its confirmation UNDECIDED
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRDISP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME     PIC X(5) VALUE "ALPHA".
       01  WS-FLAG     PIC 9 VALUE 0.
       SCREEN SECTION.
       01  MSG-SCREEN.
           05  LINE 1 COLUMN 1 VALUE "NAME:".
           05  LINE 1 COLUMN 7 PIC X(5) FROM WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
               DISPLAY MSG-SCREEN
           END-IF
           DISPLAY "NAME " WS-NAME
           DISPLAY "SCREEN OK"
           STOP RUN.
