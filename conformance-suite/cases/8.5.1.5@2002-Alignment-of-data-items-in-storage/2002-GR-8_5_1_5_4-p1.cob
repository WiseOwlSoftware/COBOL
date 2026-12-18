      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_4-p1
      *> rules: [2002-GR-8.5.1.5.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.4 p1 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X VALUE "Q".
          05 N PIC 9(5) VALUE 12345.
          05 B PIC XX VALUE "YZ".
       01 L PIC 99.
       PROCEDURE DIVISION.
           DISPLAY G
           MOVE FUNCTION LENGTH(G) TO L
           DISPLAY L
           STOP RUN.
