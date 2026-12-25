      *>--- conformance-case
      *> id: subtract-composite-of-format-2-85
      *> rules: [1985-SR-VI.6.26.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: subtract-composite-of-each-format-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.26.3 SR3: "The composite of operands must not
      *> contain more than 18 digits." In format 2 it "is determined by
      *> using all of the operands in a given statement excluding the
      *> data items that follow the word GIVING". The marked statement
      *> is of format 2: W1 with 1 integer place and V with 9 decimal
      *> places make 10 digits, and A with 10 integer places makes them
      *> 19. Fails if the limit is checked in format 1 only, or if only
      *> the first operand before FROM counts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCOMP2.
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
<<         SUBTRACT W1 A FROM V GIVING C.
           SUBTRACT CORRESPONDING G1 FROM G2.
           MOVE C TO C-E.
           MOVE X OF G2 TO X-E.
           MOVE Y OF G2 TO Y-E.
           DISPLAY C-E " " X-E " " Y-E.
           STOP RUN.
