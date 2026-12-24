      *>--- conformance-case
      *> id: 2002-GR-13_15_3-2
      *> rules: [2002-GR-13.15.3-2]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.15.3 GR2 (Screen description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR2: if HIGHLIGHT and LOWLIGHT are both in the
      *> hierarchy, the lowest-level clause takes effect; the effect is
      *> a terminal rendition, never DISPLAYed text; what the text
      *> leaves to the implementor, which this test does not show: B.3:
      *> the screen section and screen DISPLAY 'are dependent on the
      *> functionality of the processor'; rendition of
      *> HIGHLIGHT/LOWLIGHT 'is dependent upon a terminal device capable
      *> of supporting them'. Also CONSOLE is an implementor-name
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HILOTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ABCDE".
       SCREEN SECTION.
       01 SCR-MAIN HIGHLIGHT.
          05 SCR-GRP LOWLIGHT.
             10 LINE 1 COLUMN 1 VALUE "NAME:".
             10 LINE 1 COLUMN 7 PIC X(5) FROM WS-NAME HIGHLIGHT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SCREEN DEFINED"
           STOP RUN.
