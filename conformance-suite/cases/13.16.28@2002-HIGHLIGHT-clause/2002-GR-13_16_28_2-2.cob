      *>--- conformance-case
      *> id: 2002-GR-13_16_28_2-2
      *> rules: [2002-GR-13.16.28.2-2]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.28.2 GR2 (HIGHLIGHT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR2: characters 'will be displayed in the
      *> foreground color at the highest intensity' when referenced in
      *> ACCEPT/DISPLAY screen, a rendition no DISPLAY line can show;
      *> what the text leaves to the implementor, which this test does
      *> not show: B.3 item 2: 'The rendition of the monochromatic,
      *> polychromatic or other attributes specified by the following
      *> clauses is dependent upon a terminal device capable of
      *> supporting them: ... HIGHLIGHT'. Whether and how the intensity
      *> shows is the processor's (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-2); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HILITE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(5) VALUE "HELLO".
       SCREEN SECTION.
       01 SCR-MAIN.
           05 SCR-TEXT LINE 1 COLUMN 1 PIC X(5) FROM WS-MSG
              HIGHLIGHT.
       PROCEDURE DIVISION.
           DISPLAY WS-MSG
           DISPLAY "DONE"
           STOP RUN.
