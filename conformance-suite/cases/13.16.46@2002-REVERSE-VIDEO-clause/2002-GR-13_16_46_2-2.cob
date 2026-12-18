      *>--- conformance-case
      *> id: 2002-GR-13_16_46_2-2
      *> rules: [2002-GR-13.16.46.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.46.2 GR2 (REVERSE-VIDEO clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: What program-observable outcome, if any, does the
      *> 2002 text attach to REVERSE-VIDEO, given that its effect is
      *> only how characters appear on a terminal? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TXT PIC X(5) VALUE "WORLD".
       01 WS-CNT PIC 9 VALUE 0.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "HELLO" REVERSE-VIDEO.
          05 LINE 2 COLUMN 1 PIC X(5) FROM WS-TXT REVERSE-VIDEO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY SCR
           ADD 1 TO WS-CNT
           DISPLAY "TXT=" WS-TXT
           DISPLAY "CNT=" WS-CNT
           STOP RUN.
