      *>--- conformance-case
      *> id: clauses_determine_the_representation
      *> rules: [GR-8.5.1.1-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-23]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.1: "the clauses of the data description entries
      *> determine the specific representation of the data in storage."
      *> Where the text itself gives the representation, it is shown:
      *> with SIGN LEADING SEPARATE the sign is a character before the
      *> digits, with SIGN TRAILING SEPARATE one after them
      *> (§2023:13.18.52.4), and JUSTIFIED puts the characters at the
      *> other end (§2023:13.18.32.4). Where the implementor gives it
      *> (COMPUTATIONAL, PACKED-DECIMAL, NATIONAL), the value of the
      *> item does not depend on it: 1234 is moved through the three
      *> items, changed there and compared.
      *> Fails if a clause does not change the representation as the
      *> text says, or if a representation is moved or compared in
      *> place of the value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L PIC S9(3) SIGN IS LEADING SEPARATE.
       01  LX REDEFINES L PIC X(4).
       01  T PIC S9(3) SIGN IS TRAILING SEPARATE.
       01  TX REDEFINES T PIC X(4).
       01  J PIC X(4) JUSTIFIED RIGHT.
       01  D PIC 9(4) VALUE 1234.
       01  C PIC 9(4) USAGE COMPUTATIONAL.
       01  P PIC 9(4) USAGE PACKED-DECIMAL.
       01  N PIC 9(4) USAGE NATIONAL.
       01  E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -12 TO L T
           DISPLAY LX " " TX
           MOVE "AB" TO J
           DISPLAY "[" J "]"
           MOVE D TO C
           ADD 1 TO C
           MOVE C TO P
           ADD 1 TO P
           MOVE P TO N
           ADD 1 TO N
           MOVE N TO E
           DISPLAY E
           SUBTRACT 3 FROM N
           IF N = D AND D = N DISPLAY "EQUAL"
           ELSE DISPLAY "UNEQUAL" END-IF
           STOP RUN.
