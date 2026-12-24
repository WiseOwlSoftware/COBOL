      *>--- conformance-case
      *> id: pb5891_argument_float_receiver
      *> rules: [AR-15.3-6]
      *> accept: {from: 2014}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> kb/Work PB5891 review R3-1 - a function's argument is
      *> evaluated as an expression of its own, never on the binary64
      *> lane of a floating-point resultant.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified".
      *> With X = 100 and Y = 50, (Y * 100 - X * 10.25) * 4 is
      *> (5000 - 1025) * 4 = 15900, always an integer because X * 41 is
      *> one, and MOD (15900, 1000) is 900 whatever the resultant: 900
      *> is held exactly by the FLOAT-LONG item F and moved to E, as
      *> to R.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5891J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X  PIC 9(4) VALUE 100.
       01  Y  PIC 9(4) VALUE 50.
       01  R  PIC 9(4).
       01  F  FLOAT-LONG.
       01  E  PIC 9(4).
       01  R-E PIC ZZZ9.
       01  E-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD ((Y * 100 - (X * 10.25)) * 4,
               1000).
           MOVE R TO R-E
           DISPLAY "R " R-E.
           COMPUTE F = FUNCTION MOD ((Y * 100 - (X * 10.25)) * 4,
               1000).
           MOVE F TO E.
           MOVE E TO E-E
           DISPLAY "F " E-E.
           STOP RUN.
