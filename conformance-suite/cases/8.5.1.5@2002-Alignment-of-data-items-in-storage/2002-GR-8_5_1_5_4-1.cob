      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_4-1
      *> rules: [2002-GR-8.5.1.5.4-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.4 GR1 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 C1 PIC X VALUE "A".
          05 N1 PIC 9(4) USAGE BINARY SYNCHRONIZED LEFT VALUE 12.
          05 C2 PIC X VALUE "B".
          05 N2 PIC 9(4) USAGE BINARY SYNCHRONIZED VALUE 30.
       01 D PIC 9(4).
       PROCEDURE DIVISION.
           ADD N1 TO N2
           MOVE N2 TO D
           DISPLAY C1 C2 D
           STOP RUN.
