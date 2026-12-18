      *>--- conformance-case
      *> id: 2002-GR-14_8_10-p2
      *> rules: [2002-GR-14.8.10-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10 p2 (Statements). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Does the 2002 text define any observable relation between the
      *> terminal screen written by DISPLAY screen and
      *> DISPLAY-upon-standard-output lines, so a program's output can
      *> show the screen item received its data? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRDSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(5) VALUE "HELLO".
       SCREEN SECTION.
       01  SCR.
           05  LINE 1 COLUMN 1 VALUE "NAME:".
           05  LINE 1 COLUMN 7 PIC X(5) FROM WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY SCR
           DISPLAY WS-NAME
           DISPLAY "DONE"
           STOP RUN.
