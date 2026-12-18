      *>--- conformance-case
      *> id: 2002-GR-8_5_1-p2
      *> rules: [2002-GR-8.5.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1 p2 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXBITS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-GRP.
           05  WS-BITS    PIC 1(8) USAGE BIT.
       01  WS-CHR REDEFINES WS-GRP PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE X"41" TO WS-CHR
           DISPLAY WS-BITS
           MOVE X"FF" TO WS-CHR
           DISPLAY WS-BITS
           STOP RUN.
