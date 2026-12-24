      *>--- conformance-case
      *> id: 2002-GR-9_2_7-p1
      *> rules: [2002-GR-9.2.7-p1]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:9.2.7 p1 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: Color is
      *> one of the attributes that may be specified for screen items.
      *> For a monochrome terminal, the color attributes are mapped onto
      *> other attributes by the implementor; what the text leaves to
      *> the implementor, which this test does not show: "mapped onto
      *> other attributes by the implementor" leaves how color shows to
      *> the implementor. B.3 items 1-2 make the screen section and the
      *> rendition of FOREGROUND/BACKGROUND-COLOR depend on the
      *> terminal. Only acceptance of the form is portable (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row 2002-DOC-B.3-2);
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLORS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "HELLO".
       01 WS-COUNT PIC 9 VALUE 3.
       01 WS-OUT PIC Z VALUE ZERO.
       SCREEN SECTION.
       01 SCR-1 FOREGROUND-COLOR 7 BACKGROUND-COLOR 0.
          05 LINE 1 COLUMN 1 VALUE "NAME:"
             FOREGROUND-COLOR 4 BACKGROUND-COLOR 7.
          05 LINE 1 COLUMN 7 PIC X(5) FROM WS-NAME
             FOREGROUND-COLOR 2.
          05 LINE 2 COLUMN 1 PIC 9 FROM WS-COUNT
             BACKGROUND-COLOR 1.
       PROCEDURE DIVISION.
           DISPLAY WS-NAME
           ADD 1 TO WS-COUNT
           MOVE WS-COUNT TO WS-OUT
           DISPLAY WS-OUT
           STOP RUN.
