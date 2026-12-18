      *>--- conformance-case
      *> id: 2002-GR-13_16_3_2-3
      *> rules: [2002-GR-13.16.3.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.3.2 GR3 (AUTO clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Without operator input, what observable program output, if any,
      *> does the 2002 text require AUTO to produce during an ACCEPT
      *> screen statement? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AUTOTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE SPACES.
       01 WS-CODE PIC 9(3) VALUE ZERO.
       SCREEN SECTION.
       01 SCR-ENTRY.
          05 LINE 1 COLUMN 1 VALUE "NAME:".
          05 LINE 1 COLUMN 7 PIC X(5) USING WS-NAME AUTO.
          05 LINE 2 COLUMN 7 PIC 9(3) USING WS-CODE AUTO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDE" TO WS-NAME
           MOVE 123 TO WS-CODE
           DISPLAY "NAME=" WS-NAME
           DISPLAY "CODE=" WS-CODE
           IF WS-NAME = "ABCDE" AND WS-CODE = 123
              DISPLAY "AUTO INERT WITHOUT ACCEPT"
           ELSE
              DISPLAY "DATA ALTERED"
           END-IF
           STOP RUN.
