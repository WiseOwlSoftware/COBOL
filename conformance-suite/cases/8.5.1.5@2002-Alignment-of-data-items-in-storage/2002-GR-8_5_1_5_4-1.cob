      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_4-1
      *> rules: [2002-GR-8.5.1.5.4-1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-3]
      *> source-format: fixed
      *>---
      *> §2002:8.5.1.5.4 GR1 (Alignment of data items in storage). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Data may be synchronized 'By use of the
      *> SYNCHRONIZED clause.' The test uses that permitted form, but it
      *> DISPLAYs D, an unedited numeric item, which the portability
      *> rules forbid; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 C1 PIC X VALUE "A".
          05 N1 PIC 9(4) USAGE BINARY SYNCHRONIZED LEFT VALUE 12.
          05 C2 PIC X VALUE "B".
          05 N2 PIC 9(4) USAGE BINARY SYNCHRONIZED VALUE 30.
       01 D PIC ZZZ9.
       PROCEDURE DIVISION.
           ADD N1 TO N2
           MOVE N2 TO D
           DISPLAY C1 C2 D
           STOP RUN.
