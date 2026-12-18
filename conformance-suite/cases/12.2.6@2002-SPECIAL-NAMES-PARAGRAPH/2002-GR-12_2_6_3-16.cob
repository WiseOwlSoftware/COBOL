      *>--- conformance-case
      *> id: 2002-GR-12_2_6_3-16
      *> rules: [2002-GR-12.2.6.3-16]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.3 GR16 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: With no operator keystroke or terminal (batch
      *> run), what does the 2002 text require an ACCEPT screen to do,
      *> and what value, if any, must it store in the CRT STATUS item?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTSTAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CRT PIC X(3) VALUE "XXX".
       01 WS-IN  PIC X(1) VALUE SPACE.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(1) USING WS-IN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT SCR
           IF WS-CRT = "XXX"
              DISPLAY "NOT UPDATED"
           ELSE
              DISPLAY "UPDATED"
           END-IF
           STOP RUN.
