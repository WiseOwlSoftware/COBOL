      *>--- conformance-case
      *> id: 2002-GR-13_16_28_2-1
      *> rules: [2002-GR-13.16.28.2-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.28.2 GR1 (HIGHLIGHT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR1: a HIGHLIGHT clause specified at the group
      *> level applies to each elementary screen item; GR2: displayed at
      *> the highest intensity on ACCEPT/DISPLAY screen; what the text
      *> leaves to the implementor, which this test does not show: B.3:
      *> 'The rendition of the ... attributes specified by ... HIGHLIGHT
      *> is dependent upon a terminal device capable of supporting
      *> them'; the screen section itself is processor-dependent.
      *> Intensity cannot be seen in output (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-2); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HLGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ALPHA".
       01 WS-CODE PIC 9(3) VALUE 123.
       01 WS-CODE-E PIC ZZ9.
       SCREEN SECTION.
       01 SCR-MAIN HIGHLIGHT.
          05 LINE 1 COLUMN 1 VALUE "NAME:".
          05 LINE 1 COLUMN 7 PIC X(5) FROM WS-NAME.
          05 LINE 2 COLUMN 1 VALUE "CODE:".
          05 LINE 2 COLUMN 7 PIC 9(3) FROM WS-CODE.
       PROCEDURE DIVISION.
           DISPLAY WS-NAME
           MOVE WS-CODE TO WS-CODE-E
           DISPLAY WS-CODE-E
           STOP RUN.
