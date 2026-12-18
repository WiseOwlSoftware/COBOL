      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-14
      *> rules: [2002-GR-14.8.1.3-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.3 GR14 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: For ACCEPT screen-name-1, what conversion does the
      *> implementor define between the hardware device's data and the
      *> data items referenced in the screen (e.g., numeric PIC 9(3)
      *> USING input)? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCSCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(3) VALUE 123.
       01 WS-FLAG PIC X VALUE "N".
       SCREEN SECTION.
       01 SCR-IN.
          05 LINE 1 COLUMN 1 VALUE "NUM:".
          05 LINE 1 COLUMN 6 PIC 9(3) USING WS-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
              ACCEPT SCR-IN
           END-IF
           DISPLAY WS-NUM
           DISPLAY "DONE"
           STOP RUN.
