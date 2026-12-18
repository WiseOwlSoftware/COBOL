      *>--- conformance-case
      *> id: 2002-GR-13_15_3-1
      *> rules: [2002-GR-13.15.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.15.3 GR1 (Screen description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: Does the 2002 text give the lowest-level clause
      *> taking effect any outcome a batch program can observe, other
      *> than on a terminal? And must a 2002 implementation accept a
      *> SCREEN SECTION at all? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRHIER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "HELLO".
       01 WS-CODE PIC 9 VALUE 7.
       SCREEN SECTION.
       01 SCR-MAIN FOREGROUND-COLOR 2 BACKGROUND-COLOR 0.
          05 SCR-GRP FOREGROUND-COLOR 3.
             10 SCR-F1 LINE 1 COLUMN 1 PIC X(5) FROM WS-NAME
                FOREGROUND-COLOR 4.
             10 SCR-F2 LINE 2 COLUMN 1 PIC 9 FROM WS-CODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-NAME
           DISPLAY WS-CODE
           DISPLAY "DONE"
           STOP RUN.
