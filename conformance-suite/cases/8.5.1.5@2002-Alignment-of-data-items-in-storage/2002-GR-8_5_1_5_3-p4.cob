      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_3-p4
      *> rules: [2002-GR-8.5.1.5.3-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.3 p4 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITFILL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
           05 B1 PIC 1(3) USAGE BIT.
           05 C1 PIC X.
       01 G2.
           05 C2 PIC X.
           05 B2 PIC 1 USAGE BIT.
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH (G1) TO N
           MOVE N TO N-E
           DISPLAY N-E
           MOVE FUNCTION LENGTH (G2) TO N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
