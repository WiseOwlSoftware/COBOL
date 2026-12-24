      *>--- conformance-case
      *> id: 2002-GR-13_16_21_3-4
      *> rules: [2002-GR-13.16.21.3-4]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.21.3 GR4 (FOREGROUND-COLOR clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR4: When a FOREGROUND-COLOR clause is not
      *> specified or the value is not in the range 0 to 7, the
      *> foreground color is implementor-defined; what the text leaves
      *> to the implementor, which this test does not show: GR4 'the
      *> foreground color is implementor-defined' leaves open the color
      *> used when the clause is absent or out of range. Any color is
      *> visible only on a terminal, and B.3 makes screen handling and
      *> color rendition processor-dependent (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-2); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FGCOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FG-VAL PIC 9 VALUE 2.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "HELLO".
          05 LINE 2 COLUMN 1 VALUE "WORLD"
             FOREGROUND-COLOR FG-VAL.
       PROCEDURE DIVISION.
           DISPLAY "ACCEPTED"
           STOP RUN.
