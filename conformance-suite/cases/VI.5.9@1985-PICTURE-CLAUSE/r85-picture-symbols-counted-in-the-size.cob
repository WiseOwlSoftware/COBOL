      *>--- conformance-case
      *> id: r85-picture-symbols-counted-in-the-size
      *> rules: [1985-GR-VI.5.9.4-8, 1985-GR-VI.5.9.5-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.4 GR8. V "does not represent a character position
      *> and therefore is not counted in the size", and S is not
      *> counted "unless the entry is subject to a SIGN clause which
      *> specifies the optional SEPARATE CHARACTER phrase". The
      *> character T follows each item in its group. S99 has 2
      *> positions, so the third position of G1 is the T; S99 SIGN
      *> TRAILING SEPARATE has 3 and 9V9 has 2.
      *> B 0 / , . + - CR DB, the currency symbol, Z and * are each
      *> "counted in the size of the item", so the T stands behind all
      *> of them.
      *> P: among the operations that use the algebraic value is "A
      *> MOVE statement where the sending operand is numeric edited and
      *> its PICTURE character-string contains the symbol 'P' and the
      *> receiving operand is numeric or numeric edited". ZZ9PP of
      *> 12300 holds 123 and moves to 9(5) as 12300. "In all other
      *> operations the digit positions specified with the symbol 'P'
      *> are ignored": it moves to X(3) as 123.
      *> EP moves to the numeric edited EN too as 12300. "Any operation
      *> requiring a numeric sending operand" is another of them: PA,
      *> 9PP with 500, has the value 500 in ADD, and the sum with 1 is
      *> 501. VR is 99V: "When the assumed decimal point is to the right
      *> of the rightmost symbol in the string representing a digit
      *> position or scaling position, the 'V' is redundant." 12.7 is 12
      *> in it, and it has 2 positions, so T stands behind them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85SIZE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  S1 PIC S99.
           05  T1 PIC X VALUE "T".
       01  G2.
           05  S2 PIC S99 SIGN TRAILING SEPARATE.
           05  T2 PIC X VALUE "T".
       01  G3.
           05  V3 PIC 9V9.
           05  T3 PIC X VALUE "T".
       01  G4.
           05  E4 PIC +$Z,Z9.90/B.
           05  T4 PIC X VALUE "T".
       01  G5.
           05  E5 PIC **9DB.
           05  T5 PIC X VALUE "T".
       01  G6.
           05  E6 PIC 9-.
           05  F6 PIC 9CR.
           05  T6 PIC X VALUE "T".
       01  EP PIC ZZ9PP.
       01  NP PIC 9(5).
       01  XP PIC X(3).
       01  PA PIC 9PP.
       01  G7.
           05  VR PIC 99V.
           05  T7 PIC X VALUE "T".
       01  EN PIC ZZZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE 12 TO S1.
           MOVE -34 TO S2.
           MOVE 5.6 TO V3.
           MOVE 78.9 TO E4.
           MOVE -4 TO E5 E6 F6.
           IF G1 (3:1) = "T" DISPLAY "S99 HAS 2"
               ELSE DISPLAY "S99 WRONG".
           DISPLAY "[" G2 "][" G3 "]".
           DISPLAY "[" G4 "][" G5 "][" G6 "]".
           MOVE 12300 TO EP.
           MOVE EP TO NP.
           MOVE NP TO EN.
           MOVE EP TO XP.
           DISPLAY "[" EN "][" XP "]".
           MOVE 0 TO EN.
           MOVE EP TO EN.
           DISPLAY "[" EN "]".
           MOVE 500 TO PA.
           ADD 1 PA GIVING EN.
           DISPLAY "[" EN "]".
           MOVE 12.7 TO VR.
           MOVE VR TO EN.
           DISPLAY "[" EN "][" G7 "]".
           STOP RUN.
