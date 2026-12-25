      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-8-legal
      *> rules: [2014-SR-13.18.40.2-8, SR-13.18.40.3-12,
      *>    2002-SR-13.16.38.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.2 SR8 (§2023:13.18.40.3 SR12, §2002:13.16.38.2
      *> SR9): character-string-1 shall contain "at least one of the
      *> symbols from the set 'A', 'N', 'X', 'Z', '1', '9', '*'", or two
      *> occurrences of a sign symbol or the currency symbol.
      *> 1, *, Z, A and X each stand alone in a string, and -- is two
      *> occurrences of a sign. 0 under * is an asterisk: the only digit
      *> position is suppressed.
      *> Fails if the set lacks one of these members.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3505.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 1.
       01  B PIC --.
       01  C PIC *.
       01  D PIC Z.
       01  E PIC A.
       01  F PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE B"1" TO A.
           MOVE -5 TO B.
           MOVE 0 TO C.
           MOVE 7 TO D.
           MOVE "Q" TO E.
           MOVE "?" TO F.
           IF A = B"1"
               DISPLAY "ONE"
           END-IF.
           DISPLAY "[" B "][" C "][" D "][" E "][" F "]".
           STOP RUN.
