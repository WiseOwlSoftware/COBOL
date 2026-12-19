      *>--- conformance-case
      *> id: 2002-GR-13_16_46_2-2
      *> rules: [2002-GR-13.16.46.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.46.2 GR2 (REVERSE-VIDEO clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR2: characters shown with foreground and
      *> background colors exchanged when referenced in an ACCEPT screen
      *> or DISPLAY screen statement; monochrome uses reverse-video
      *> attribute; what the text leaves to the implementor, which this
      *> test does not show: B.3 item 2: rendition of REVERSE-VIDEO 'is
      *> dependent upon a terminal device capable of supporting' it.
      *> Item 1: the screen section and DISPLAY screen depend on the
      *> processor. Neither the rendition nor screen output is portable
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-2); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TXT PIC X(5) VALUE "WORLD".
       01 WS-CNT PIC 9 VALUE 0.
       01 WS-CNT-E PIC 9.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "HELLO" REVERSE-VIDEO.
          05 LINE 2 COLUMN 1 PIC X(5) FROM WS-TXT REVERSE-VIDEO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO WS-CNT
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "TXT=" WS-TXT
           DISPLAY "CNT=" WS-CNT-E
           STOP RUN.
