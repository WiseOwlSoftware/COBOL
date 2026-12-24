      *>--- conformance-case
      *> id: 2002-GR-13_16_33_3-13
      *> rules: [2002-GR-13.16.33.3-13]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.33.3 GR13 (LINE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR13: if the LINE clause is omitted, LINE 1 is
      *> assumed for the first screen item and the previous item's line
      *> for later ones; only an ACCEPT/DISPLAY screen statement can
      *> show this; what the text leaves to the implementor, which this
      *> test does not show: B.3 item 1: 'the screen section, the screen
      *> format of the ACCEPT statement, and the screen format of the
      *> DISPLAY statement are dependent on the functionality of the
      *> processor'. Where screen items appear is left to the processor
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LINEOMIT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-A PIC X(2) VALUE "CD".
000600 SCREEN SECTION.
000700 01 SCR.
000800    05 S1 COLUMN 1 VALUE "AB".
000900    05 S2 COLUMN 10 PIC X(2) FROM WS-A.
001000    05 S3 COLUMN 20 VALUE "EF".
001100 PROCEDURE DIVISION.
001200 MAIN-PARA.
001300     DISPLAY "LINE CLAUSE OMITTED ACCEPTED"
001400     DISPLAY WS-A
001500     STOP RUN.
