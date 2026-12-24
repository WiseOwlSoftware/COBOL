      *>--- conformance-case
      *> id: 2002-GR-13_16_4_3-4
      *> rules: [2002-GR-13.16.4.3-4]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.4.3 GR4 (BACKGROUND-COLOR clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR4: when a BACKGROUND-COLOR clause is not
      *> specified or the value is not in the range 0 to 7, the
      *> background color is implementor-defined; what the text leaves
      *> to the implementor, which this test does not show: "the
      *> background color is implementor-defined" leaves open the color
      *> used when the clause is absent or out of range. Screen
      *> rendition is processor-dependent (B.3 items 1, 2). The test's
      *> IF reads only WS-COLOR, not the rule (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-2); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BGCOLOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COLOR PIC 9 VALUE 9.
       SCREEN SECTION.
       01 SCR-A.
          05 LINE 1 COLUMN 1 VALUE "A" BACKGROUND-COLOR 2.
          05 LINE 2 COLUMN 1 VALUE "B" BACKGROUND-COLOR WS-COLOR.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE"
           STOP RUN.
