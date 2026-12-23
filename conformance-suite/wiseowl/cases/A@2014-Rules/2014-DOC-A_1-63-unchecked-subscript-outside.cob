      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript-outside
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-BOUND-SUBSCRIPT, a record held as characters and an
      *>   occurrence that stands outside it.
      *> Past the record every position is a space, X"20", whatever
      *>   the usage: a DISPLAY number has no digit and is 0, two
      *>   bytes of binary are X"2020" = 8224, two of packed decimal
      *>   have the digits 202, a national item is spaces. A bit item
      *>   is zeros.
      *> Before the record an item reads the first characters of
      *>   the record, but a national item reads spaces and a bit
      *>   item zeros.
      *> A character item that begins inside the record and ends
      *>   past it reads its characters and then spaces, and a store
      *>   there changes the part inside. A store that begins outside
      *>   the record is lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63SO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC S99.
       01 GD.
          05 D PIC 9(2) OCCURS 2.
       01 GD-R REDEFINES GD PIC X(4).
       01 GC.
          05 C PIC S9(4) BINARY OCCURS 2.
       01 GC-R REDEFINES GC PIC X(4).
       01 GP.
          05 P PIC S9(3) PACKED-DECIMAL OCCURS 2.
       01 GP-R REDEFINES GP PIC X(4).
       01 GN.
          05 N PIC N OCCURS 2.
       01 GN-R REDEFINES GN PIC X(4).
       01 GB.
          05 B PIC 1(8) USAGE BIT OCCURS 2.
       01 GB-R REDEFINES GB PIC X(2).
       01 GS.
          05 S PIC X(2) OCCURS 2.
          05 F PIC X.
       01 GS-R REDEFINES GS PIC X(5).
       01 K PIC -9(5).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "1234" TO GD-R.
           MOVE 1 TO C (1).
           MOVE 2 TO C (2).
           MOVE 345 TO P (1).
           MOVE 678 TO P (2).
           MOVE N"a" TO N (1).
           MOVE N"b" TO N (2).
           MOVE B"01000001" TO B (1) B (2).
           MOVE "vwxyz" TO GS-R.
           MOVE 9 TO I.
           PERFORM SHOW.
           PERFORM STORE.
           MOVE -9 TO I.
           PERFORM SHOW.
           PERFORM STORE.
           MOVE 1 TO I.
           PERFORM SHOW.
           MOVE 3 TO I.
           DISPLAY "ACROSS THE END [" S (I) "]".
           MOVE "##" TO S (I).
           DISPLAY "THEN " GS.
           STOP RUN.
       SHOW.
           MOVE D (I) TO K.
           DISPLAY I " DISPLAY " K WITH NO ADVANCING.
           MOVE C (I) TO K.
           DISPLAY " BINARY " K WITH NO ADVANCING.
           MOVE P (I) TO K.
           DISPLAY " PACKED " K.
           DISPLAY "    NATIONAL [" N (I) "] BIT [" B (I)
               "] CHARACTERS [" S (I) "]".
       STORE.
           MOVE 9 TO D (I) C (I) P (I).
           MOVE N"#" TO N (I).
           MOVE B"11111111" TO B (I).
           MOVE "##" TO S (I).
