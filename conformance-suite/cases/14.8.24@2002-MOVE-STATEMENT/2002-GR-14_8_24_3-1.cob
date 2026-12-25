      *>--- conformance-case
      *> id: 2002-GR-14_8_24_3-1
      *> rules: [2002-GR-14.8.24.3-1, 2014-GR-14.9.24.3-1,
      *>    GR-14.9.25.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.24.3 GR1 (MOVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> A function-identifier "is evaluated only once": X takes BA from
      *> REVERSE of AB, and Y the same BA. A second evaluation, for Y,
      *> reverses the new X and gives AB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVETEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA VALUE "213".
          05 A PIC 9 OCCURS 3 TIMES.
       01 B PIC 9 VALUE 1.
       01 TC VALUE "000".
          05 C PIC 9 OCCURS 3 TIMES.
       01  B-E PIC X.
       01  X PIC X(2) VALUE "AB".
       01  Y PIC X(2) VALUE "??".
       PROCEDURE DIVISION.
           MOVE A (B) TO B, C (B).
           MOVE B TO B-E
           DISPLAY B-E.
           DISPLAY TC.
           MOVE FUNCTION REVERSE (X) TO X, Y.
           DISPLAY X " " Y.
           STOP RUN.
