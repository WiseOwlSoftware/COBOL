      *>--- conformance-case
      *> id: w85_1985-SR-VI_6_26_3-2-3
      *> rules: [1985-SR-VI.6.26.3-2, 1985-SR-VI.6.26.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.26.3 SR2 (THE SUBTRACT STATEMENT): "Each
      *>   literal must be a numeric literal." and SR3: "The
      *>   composite of operands must not contain more than 18
      *>   digits." (a. in format 1 the composite is
      *>   determined by using all of the operands in a given
      *>   statement, b. in format 2 by using all of them
      *>   "excluding the data items that follow the word
      *>   GIVING", c. in format 3 separately for each pair of
      *>   corresponding data items). The legal forms: every
      *>   literal is numeric (1.5, 3, 4, 20) and each
      *>   composite is at most 18 digits: A and B are nine
      *>   digits, so the composite of format 1 is exactly 18
      *>   digits; in format 2 the 18-digit item C follows
      *>   GIVING and is excluded; in format 3 each pair is
      *>   nine digits.
      *> Derivation (the values are those of the arithmetic):
      *>   F1: 987654321 - 123456789 = 864197532. F2: the same
      *>   difference in C, shown in the 18 positions of PIC
      *>   Z(17)9, nine leading zeros replaced by spaces
      *>   (§1985:VI.5.9.4 GR8, the symbol Z: "which will be
      *>   replaced by a space character when the content of
      *>   that character position is a leading zero."): nine
      *>   spaces then 864197532. F3: N1 OF G2 = 987654321 -
      *>   123456789 = 864197532. LIT X: 10.0 - 1.5 = 8.5,
      *>   shown in PIC 99.9 as 08.5. LIT R: 20 - 3 - 4 = 13.
      *> How it can fail: a compiler that rejects a nine-digit
      *>   pair as an over-long composite, rejects a decimal
      *>   numeric literal operand, or computes a wrong
      *>   difference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SUBTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A      PIC 9(9) VALUE 123456789.
       01  B      PIC 9(9) VALUE 987654321.
       01  C      PIC 9(18) VALUE ZERO.
       01  X      PIC 99V9 VALUE 10.0.
       01  R      PIC 99 VALUE ZERO.
       01  G1.
           05  N1 PIC 9(9) VALUE 123456789.
       01  G2.
           05  N1 PIC 9(9) VALUE 987654321.
       01  E9     PIC Z(8)9.
       01  E18    PIC Z(17)9.
       01  E3     PIC 99.9.
       01  E2     PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SUBTRACT A FROM B.
           MOVE B TO E9.
           DISPLAY "F1 B=" E9.
           MOVE 987654321 TO B.
           SUBTRACT A FROM B GIVING C.
           MOVE C TO E18.
           DISPLAY "F2 C=" E18.
           SUBTRACT CORRESPONDING G1 FROM G2.
           MOVE N1 OF G2 TO E9.
           DISPLAY "F3 N1=" E9.
           SUBTRACT 1.5 FROM X.
           MOVE X TO E3.
           DISPLAY "LIT X=" E3.
           SUBTRACT 3 4 FROM 20 GIVING R.
           MOVE R TO E2.
           DISPLAY "LIT R=" E2.
           STOP RUN.
