      *>--- conformance-case
      *> id: suite14_blank_when_zero_symbols
      *> rules: [SR-13.18.40.3-22, 2014-SR-13.18.40.2-19,
      *>    2002-SR-13.16.38.2-18]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.2 SR19: "Neither the symbol 'S' nor the symbol
      *> '*' shall be specified in character-string-1 when the BLANK
      *> WHEN ZERO clause is specified for the subject of the entry."
      *> The legal side: A, B, C and D have the clause and none of the
      *> two symbols; the other sign symbols ('-', 'CR') and the other
      *> zero suppression symbol ('Z') are free. F has '*' and N has
      *> 'S', and neither has the clause. A value of zero makes an item
      *> with the clause all spaces, and F keeps its asterisks.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BWZSY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC ZZ9 BLANK WHEN ZERO.
       01  B PIC 9(3) BLANK WHEN ZERO.
       01  C PIC --9.99 BLANK WHEN ZERO.
       01  D PIC 9(2)CR BLANK WHEN ZERO.
       01  F PIC **9.
       01  N PIC S9(2)V99 VALUE -7.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM SHOW-P
           MOVE 0 TO N
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           MOVE N TO A
           MOVE N TO B
           MOVE N TO C
           MOVE N TO D
           MOVE N TO F
           DISPLAY "[" A "][" B "][" C "][" D "][" F "]".
