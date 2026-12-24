      *>--- conformance-case
      *> id: 2002-GR-13_16_21_3-3
      *> rules: [2002-GR-13.16.21.3-3]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.21.3 GR3 (FOREGROUND-COLOR clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: Does the 2002 text define any program-observable
      *> effect of FOREGROUND-COLOR, such as a value a program can read
      *> back, so that inheritance by elementary screen items can be
      *> shown by output? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FGCOLOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "WORLD".
       SCREEN SECTION.
       01 SCR-MAIN FOREGROUND-COLOR 2.
          05 LINE 1 COLUMN 1 VALUE "HELLO".
          05 LINE 2 COLUMN 1 PIC X(5) FROM WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-NAME
           DISPLAY "DONE"
           STOP RUN.
