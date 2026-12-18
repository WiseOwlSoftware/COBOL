      *>--- conformance-case
      *> id: 2002-GR-9_2_3-4
      *> rules: [2002-GR-9.2.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.3 GR4 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Under what conditions does a screen ACCEPT or DISPLAY complete
      *> unsuccessfully, and which exception condition is set,
      *> observable through EXCEPTION-STATUS, when it does? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ABCDE".
       SCREEN SECTION.
       01 SCR1.
          05 LINE 1 COLUMN 1 PIC X(5) FROM WS-NAME.
       PROCEDURE DIVISION.
           IF FUNCTION EXCEPTION-STATUS = SPACES
              DISPLAY "NO EXCEPTION"
           END-IF
           DISPLAY WS-NAME
           STOP RUN.
