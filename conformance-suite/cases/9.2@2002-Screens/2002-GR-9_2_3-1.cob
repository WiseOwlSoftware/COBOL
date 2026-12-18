      *>--- conformance-case
      *> id: 2002-GR-9_2_3-1
      *> rules: [2002-GR-9.2.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.3 GR1 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> When an ACCEPT screen statement runs without operator input (no
      *> terminal, or no termination key pressed), does it complete
      *> normally with CRT status key 1 = '0', and is any outcome
      *> defined at all? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CRT PIC X(4) VALUE SPACES.
       01 WS-IN  PIC X(3) VALUE "ABC".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(3) USING WS-IN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT SCR
           IF WS-CRT (1:1) = "0"
               DISPLAY "NORMAL TERMINATION"
           ELSE
               DISPLAY "OTHER STATUS"
           END-IF
           STOP RUN.
