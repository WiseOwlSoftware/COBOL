      *>--- conformance-case
      *> id: 2002-GR-13_16_4_3-1
      *> rules: [2002-GR-13.16.4.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.4.3 GR1 (BACKGROUND-COLOR clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: Does the 2002 text define any observable result
      *> (exception condition, diagnostic, or defined screen effect)
      *> when identifier-1 of BACKGROUND-COLOR is outside 0 to 7 at a
      *> screen DISPLAY/ACCEPT, or is it undefined? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BGCOLOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-BG     PIC 99 VALUE 0.
       01 WS-COUNT  PIC 9  VALUE 0.
       01 WS-SHOW   PIC 9  VALUE 0.
       SCREEN SECTION.
       01 COLOR-SCREEN.
          05 LINE 1 COLUMN 1 VALUE "HELLO"
             BACKGROUND-COLOR IS WS-BG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING WS-BG FROM 0 BY 1 UNTIL WS-BG > 7
               IF WS-BG >= 0 AND WS-BG <= 7
                   ADD 1 TO WS-COUNT
               END-IF
           END-PERFORM
           MOVE 4 TO WS-BG
           IF WS-SHOW = 1
               DISPLAY COLOR-SCREEN
           END-IF
           DISPLAY "VALID COLORS " WS-COUNT
           DISPLAY "BG " WS-BG
           STOP RUN.
