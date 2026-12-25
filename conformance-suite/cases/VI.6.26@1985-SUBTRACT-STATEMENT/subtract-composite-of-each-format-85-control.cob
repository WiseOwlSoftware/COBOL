      *>--- conformance-case
      *> id: subtract-composite-of-each-format-85-control
      *> rules: [1985-SR-VI.6.26.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.26.3 SR3: "In format 2 the composite of operands is
      *> determined by using all of the operands in a given statement
      *> excluding the data items that follow the word GIVING": W1, A
      *> and B make 10 digits, and 19 with C. "In format 3 the composite of
      *> operands is determined separately for each pair of
      *> corresponding data items": the pair X has 10 digits, the pair
      *> Y has 9, both together 19. Both statements are legal: C is 12
      *> - (0 + 7), X is 12 - 7, Y is .75 - .25. Fails if the item after
      *> GIVING counts, or if one composite is made of all pairs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCOMPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC 9 VALUE 0.
       01  A PIC 9(10) VALUE 7.
       01  B PIC 9(10) VALUE 12.
       01  V PIC V9(9) VALUE 0.
       01  C PIC 9(9)V9(9) VALUE 0.
       01  G1.
           05  W PIC 9 VALUE 0.
           05  X PIC 9(10) VALUE 7.
           05  Y PIC V9(9) VALUE .25.
       01  G2.
           05  W PIC 9 VALUE 0.
           05  X PIC 9(10) VALUE 12.
           05  Y PIC V9(9) VALUE .75.
       01  G3.
           05  W PIC 9 VALUE 0.
           05  X PIC V9(9) VALUE 0.
       01  C-E PIC Z9.9.
       01  X-E PIC Z9.
       01  Y-E PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           SUBTRACT W1 A FROM B GIVING C.
           SUBTRACT CORRESPONDING G1 FROM G2.
           MOVE C TO C-E.
           MOVE X OF G2 TO X-E.
           MOVE Y OF G2 TO Y-E.
           DISPLAY C-E " " X-E " " Y-E.
           STOP RUN.
