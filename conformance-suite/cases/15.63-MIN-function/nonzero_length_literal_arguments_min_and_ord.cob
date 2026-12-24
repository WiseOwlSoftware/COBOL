      *>--- conformance-case
      *> id: nonzero_length_literal_arguments_min_and_ord
      *> rules: [AR-15.63.3-3, AR-15.71.3-2, AR-15.72.3-2,
      *>    2014-AR-15.59.2-3, 2014-AR-15.66.2-2, 2014-AR-15.67.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> MIN, ORD-MAX and ORD-MIN have the same rule: "Argument-1 shall
      *> not be a zero-length literal." (§2014:15.59.2 AR3,
      *> §2014:15.66.2 AR2, §2014:15.67.2 AR2). The legal side: every
      *> argument is a literal of one character or more, of the lengths
      *> 1, 2 and 3, and a literal of one space.
      *>
      *> The program collating sequence is STANDARD-1, in which the
      *> space comes before every letter and the letters are in
      *> alphabetical order. The shorter operand of a comparison is
      *> extended with spaces. Among "C", "AB" and "AAA" the least is
      *> "AAA" and the greatest "C"; among "C", " " and "AB" the least
      *> is the space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E24.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS A7.
       SPECIAL-NAMES.
           ALPHABET A7 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X(5).
       01  N PIC 9.
       01  N-X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION MIN ("C" "AB" "AAA") TO R.
           DISPLAY "MIN [" R "]".
           MOVE FUNCTION MIN ("C" " " "AB") TO R.
           DISPLAY "MIN [" R "]".
           COMPUTE N = FUNCTION ORD-MAX ("AB" "C" "AAA").
           MOVE N TO N-X.
           DISPLAY "ORD-MAX " N-X.
           COMPUTE N = FUNCTION ORD-MIN ("AB" "C" "AAA").
           MOVE N TO N-X.
           DISPLAY "ORD-MIN " N-X.
           STOP RUN.
