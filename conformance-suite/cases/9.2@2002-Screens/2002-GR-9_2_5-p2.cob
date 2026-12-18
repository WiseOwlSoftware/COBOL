      *>--- conformance-case
      *> id: 2002-GR-9_2_5-p2
      *> rules: [2002-GR-9.2.5-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.5 p2 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> With no operator or terminal, does ACCEPT SCR end successfully,
      *> and what cursor position, and so which DISPLAYed line, does the
      *> 2002 text require? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS CURSOR-POS
           CRT STATUS IS CRT-STAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CURSOR-POS.
           03  CUR-LINE        PIC 9(3).
           03  CUR-COL         PIC 9(3).
       01  CRT-STAT.
           03  CRT-K1          PIC X.
           03  CRT-K2          PIC X.
           03  CRT-K3          PIC X.
       01  WS-IN               PIC X(5) VALUE SPACES.
       SCREEN SECTION.
       01  SCR.
           05  LINE 1 COLUMN 1 PIC X(5) USING WS-IN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ZERO TO CUR-LINE
           MOVE ZERO TO CUR-COL
           DISPLAY SCR
           ACCEPT SCR
           IF CRT-K1 = "0" OR CRT-K1 = "1"
              IF CUR-LINE >= 1 AND CUR-COL >= 1
                 DISPLAY "CURSOR SET"
              ELSE
                 DISPLAY "CURSOR NOT SET"
              END-IF
           ELSE
              DISPLAY "ACCEPT UNSUCCESSFUL"
           END-IF
           STOP RUN.
