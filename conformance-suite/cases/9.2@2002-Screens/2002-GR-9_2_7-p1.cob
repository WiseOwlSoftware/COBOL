      *>--- conformance-case
      *> id: 2002-GR-9_2_7-p1
      *> rules: [2002-GR-9.2.7-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.7 p1 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLORS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "HELLO".
       01 WS-COUNT PIC 9 VALUE 3.
       SCREEN SECTION.
       01 SCR-1 FOREGROUND-COLOR 7 BACKGROUND-COLOR 0.
          05 LINE 1 COLUMN 1 VALUE "NAME:"
             FOREGROUND-COLOR 4 BACKGROUND-COLOR 7.
          05 LINE 1 COLUMN 7 PIC X(5) FROM WS-NAME
             FOREGROUND-COLOR 2.
          05 LINE 2 COLUMN 1 PIC 9 FROM WS-COUNT
             BACKGROUND-COLOR 1.
       PROCEDURE DIVISION.
           DISPLAY WS-NAME
           ADD 1 TO WS-COUNT
           DISPLAY WS-COUNT
           STOP RUN.
