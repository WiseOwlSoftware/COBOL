      *>--- conformance-case
      *> id: 2002-GR-8_5_2-p2
      *> rules: [2002-GR-8.5.2-p2,
      *>    2014-GR-8.5.2-p2, 2002-GR-8.5.2.2-3, 2014-GR-8.5.2.2-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.2 p2 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N PIC 9(3) VALUE 12.
          05 S PIC X(2) VALUE "ab".
       PROCEDURE DIVISION.
           DISPLAY "[" FUNCTION UPPER-CASE(G) "]"
           STOP RUN.
