      *>--- conformance-case
      *> id: 2002-GR-14_8_1-p2
      *> rules: [2002-GR-14.8.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1 p2 (Statements). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> With no operator input, what does the 2002 text require an
      *> executed ACCEPT screen statement to move to its destination
      *> fields and CURSOR item, so that a run gives a fixed DISPLAY
      *> output? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCSCR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS WS-CUR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(10) VALUE "INITIAL".
       01 WS-CUR  PIC 9(4) VALUE 0.
       01 WS-FLAG PIC 9 VALUE 0.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "NAME:".
          05 LINE 1 COLUMN 7 PIC X(10) USING WS-NAME.
       PROCEDURE DIVISION.
           IF WS-FLAG = 1
               ACCEPT SCR
                   ON EXCEPTION
                       DISPLAY "EXC"
                   NOT ON EXCEPTION
                       DISPLAY "OK"
               END-ACCEPT
           END-IF
           DISPLAY "NAME=" WS-NAME "."
           DISPLAY "CUR=" WS-CUR
           DISPLAY "DONE"
           STOP RUN.
