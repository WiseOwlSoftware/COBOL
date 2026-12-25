      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_3-p1
      *> rules: [2002-GR-8.5.1.5.3-p1, GR-8.5.1.6.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.6.3 p1: an elementary bit data item that follows
      *> one of the same level is "at the next bit position in storage".
      *> Eight items of one bit are one byte, and C is the second.
      *> §2002:8.5.1.5.3 p1 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W.
          05 G GROUP-USAGE BIT.
             10 B1 PIC 1.
             10 B2 PIC 1.
             10 B3 PIC 1.
             10 B4 PIC 1.
             10 B5 PIC 1.
             10 B6 PIC 1.
             10 B7 PIC 1.
             10 B8 PIC 1.
          05 C PIC X.
       01 N PIC 9(4).
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION BYTE-LENGTH(W) TO N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
