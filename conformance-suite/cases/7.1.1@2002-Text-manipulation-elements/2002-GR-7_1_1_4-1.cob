      *>--- conformance-case
      *> id: 2002-GR-7_1_1_4-1
      *> rules: [2002-GR-7.1.1.4-1]
      *> accept: [2002]
      *> files: [SEPCPY.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.1.4 GR1 (Text manipulation elements). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TXTSEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STR PIC X(5) VALUE "ABCDE".
       01 WS-OUT PIC X(1) VALUE SPACE.
       01 WS-POS PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY SEPCPY REPLACING ==WS-POS== BY ==3==.
           DISPLAY WS-OUT
           STOP RUN.
