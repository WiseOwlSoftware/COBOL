      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_3-p2
      *> rules: [2002-GR-8.5.1.5.3-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.3 p2 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  G1.
               10  A  PIC 1 USAGE BIT.
           05  C  PIC 1 USAGE BIT.
       01  N  PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION BYTE-LENGTH(G) TO N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
