      *>--- conformance-case
      *> id: suite14_float_extended_moves
      *> rules: [GR-14.6.8.3-1, 2014-GR-14.6.8.2-1, GR-14.6.8.2-2,
      *>    2014-GR-14.6.8.1-2]
      *> accept: {from: 2014}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2014:14.6.8.2 GR1: "the content of the receiving operand is
      *> set to the algebraic value of the sending operand"
      *> §2014:14.6.8.1 GR2: "the implementor defines the manner in
      *> which the value is converted to a fixed-point value"
      *> A FLOAT-EXTENDED receiver takes the algebraic value of the
      *> sender, and a FLOAT-EXTENDED sender is converted to a
      *> fixed-point value. The implementor defines the manner of that
      *> conversion; the two values have an exact binary representation,
      *> so every manner that gives the value of the item gives these
      *> lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WO7TO0R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE FLOAT-EXTENDED.
       01 S PIC S9(4)V9(4) VALUE -12.5.
       01 E PIC -(4)9.9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE S TO X
           IF X = -12.5
               DISPLAY "VALUE KEPT"
           ELSE
               DISPLAY "CHANGED"
           END-IF
           MOVE X TO E
           DISPLAY E
           MOVE 0.5 TO X
           MOVE X TO E
           DISPLAY E
           STOP RUN.
