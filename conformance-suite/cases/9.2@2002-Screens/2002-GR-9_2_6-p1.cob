      *>--- conformance-case
      *> id: 2002-GR-9_2_6-p1
      *> rules: [2002-GR-9.2.6-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.6 p1 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> With no operator input, what must an ACCEPT of an input screen
      *> show? Which keys move the cursor, and when is the current item
      *> assigned? The text calls the keys context-dependent and says
      *> 'may'. Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       01 WS-B PIC 9(2) VALUE 42.
       SCREEN SECTION.
       01 SCR-IN.
          05 LINE 1 COLUMN 1 PIC X(3) USING WS-A.
          05 LINE 1 COLUMN 5 PIC 9(2) USING WS-B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-A
           DISPLAY WS-B
           STOP RUN.
