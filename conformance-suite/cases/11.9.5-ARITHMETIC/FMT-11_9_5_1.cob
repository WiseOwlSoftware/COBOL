      *>--- conformance-case
      *> id: FMT-11_9_5_1
      *> rules: [FMT-11.9.5.1]
      *> accept: {from: 2023}
      *> requires: [A.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.9.5.1 (ARITHMETIC clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARITHT.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A        PIC 9 VALUE 1.
       01  B        PIC 9 VALUE 3.
       01  R        PIC 9V9(4).
       01  R-ED     PIC 9.9999.
       01  H        PIC 99V9.
       01  H-ED     PIC 99.9.
       PROCEDURE DIVISION.
           COMPUTE R = A / B * B
           MOVE R TO R-ED
           DISPLAY R-ED
           COMPUTE H = 7 / 2
           MOVE H TO H-ED
           DISPLAY H-ED
           STOP RUN.
