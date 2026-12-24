      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-19
      *> rules: [2002-GR-14.8.1.3-19]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:14.8.1.3 GR19 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR19: each screen item is displayed on the
      *> terminal screen in accordance with any attributes...; ACCEPT
      *> SCR is never executed (WS-RUN = "N"), so the output never shows
      *> it; what the text leaves to the implementor, which this test
      *> does not show: B.3: 'The rendition of the ... attributes
      *> specified by ... HIGHLIGHT ... is dependent upon a terminal
      *> device capable of supporting them'; the screen section depends
      *> on processor functionality. How items look is open (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row 2002-DOC-B.3-2);
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR19.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ABCDE".
       01 WS-RUN  PIC X VALUE "N".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "NAME:".
          05 LINE 1 COLUMN 7 PIC X(5) USING WS-NAME HIGHLIGHT.
       PROCEDURE DIVISION.
           IF WS-RUN = "Y"
              ACCEPT SCR
           END-IF
           DISPLAY WS-NAME
           DISPLAY "DONE"
           STOP RUN.
