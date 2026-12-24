      *>--- conformance-case
      *> id: 2002-GR-9_2_1-p3
      *> rules: [2002-GR-9.2.1-p3]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:9.2.1 p3 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Does the 2002 text define any program-observable effect, such
      *> as a value a program can read back or display, of the visible
      *> attributes associated with each display location? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRATTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ALPHA".
       SCREEN SECTION.
       01 MAIN-SCREEN.
          05 LINE 1 COLUMN 1 VALUE "NAME:" HIGHLIGHT.
          05 LINE 1 COLUMN 7 PIC X(5) USING WS-NAME REVERSE-VIDEO.
       PROCEDURE DIVISION.
           DISPLAY WS-NAME
           MOVE "BRAVO" TO WS-NAME
           DISPLAY WS-NAME
           STOP RUN.
