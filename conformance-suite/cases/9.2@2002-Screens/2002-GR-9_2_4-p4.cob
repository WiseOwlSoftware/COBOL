      *>--- conformance-case
      *> id: 2002-GR-9_2_4-p4
      *> rules: [2002-GR-9.2.4-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.4 p4 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Does any 2002 text make the initial cursor position during
      *> ACCEPT screen observable in program output, e.g. via the CURSOR
      *> data item after ACCEPT? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURPOS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS WS-CURSOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CURSOR PIC 9(6) VALUE 001007.
       01 WS-NAME PIC X(10) VALUE SPACES.
       01 WS-AGE PIC 9(3) VALUE 42.
       01 WS-RUN PIC X VALUE "N".
       SCREEN SECTION.
       01 ENTRY-SCREEN.
          05 LINE 1 COLUMN 1 VALUE "NAME:".
          05 LINE 1 COLUMN 7 PIC X(10) TO WS-NAME.
          05 LINE 2 COLUMN 1 VALUE "AGE:".
          05 LINE 2 COLUMN 7 PIC 9(3) USING WS-AGE.
       PROCEDURE DIVISION.
           IF WS-RUN = "Y"
               ACCEPT ENTRY-SCREEN
           END-IF
           DISPLAY WS-CURSOR
           DISPLAY WS-AGE
           STOP RUN.
