      *>--- conformance-case
      *> id: 2002-GR-9_2_3-2
      *> rules: [2002-GR-9.2.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.3 GR2 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> With no operator, can any program reach status-key-1 value 1
      *> ('termination by a function key keystroke'), given that the
      *> 2002 text leaves which keys are function keys to the
      *> implementor? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTFKEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CRT    PIC X(3) VALUE SPACES.
       01 WS-FLAG   PIC 9 VALUE 0.
       01 WS-NAME   PIC X(5) VALUE SPACES.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) USING WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
              ACCEPT SCR
              IF WS-CRT (1:1) = "1"
                 DISPLAY "FUNCTION KEY"
              END-IF
           END-IF
           DISPLAY "SCREEN OK"
           STOP RUN.
