      *>--- conformance-case
      *> id: 2002-GR-13_16_7_2-5
      *> rules: [2002-GR-13.16.7.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.7.2 GR5 (BLANK clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Since BLANK only governs erasing the terminal display, and the
      *> 2002 text gives no data or DISPLAY-visible effect of BLANK
      *> during ACCEPT screen, what program output could show whether it
      *> was ignored? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLANKACC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-IN     PIC X(5) VALUE SPACES.
       01  WS-OTHER  PIC X(3) VALUE SPACES.
       SCREEN SECTION.
       01  S1 BLANK SCREEN.
           05  LINE 1 COLUMN 1 VALUE "NAME:".
           05  LINE 1 COLUMN 7 PIC X(5) TO WS-IN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO WS-OTHER
           ACCEPT S1
           DISPLAY WS-OTHER
           DISPLAY "END"
           STOP RUN.
