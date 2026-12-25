      *>--- conformance-case
      *> id: pb7030_arith_order_and_pairs_85
      *> rules: [1985-GR-VI.6.2.3-2, 1985-SR-VI.6.2.3-3,
      *>    2014-GR-8.8.1.1-2, 2014-GR-8.8.1.1-3, 2014-SR-8.8.1.1-4,
      *>    GR-8.8.1.2-3, 2002-GR-8.8.1.1-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.6.2.3 GR2 - with no parentheses, consecutive operations
      *> of one hierarchical level run left to right: L1 100 / 5 / 2 is
      *> 10 (right to left gives 40); L2 10 - 4 - 3 is 3 (right to left
      *> 9); L3 8 / 2 * 3 is 12 (right to left 1); parentheses change
      *> it: L4 10 - (4 - 3) is 9. L5 shows the precedence between the
      *> levels: 7 + 3 * 2 ** 2 - 1 is 18.
      *> §1985:VI.6.2.3 SR3 - the symbol pairs of table 1 marked P:
      *> an operator then a left parenthesis and a left parenthesis
      *> then a unary operator (L6: 7 * (- 3) is -21), a unary operator
      *> then a left parenthesis (L7: - (7 + 3) is -10), a unary
      *> operator first then an identifier (L8: + 7 * 2 is 14), a right
      *> parenthesis then an operator then a left parenthesis (L9:
      *> (7 + 3) * (7 - 3) is 40) and a right parenthesis then a right
      *> parenthesis (L10: ((7 + 3) * 2) / 5 is 4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030A1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99 VALUE 7.
       01  B PIC 99 VALUE 3.
       01  R PIC S9(4).
       01  E PIC -(4)9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = 100 / 5 / 2.
           MOVE R TO E
           DISPLAY "L1 " E.
           COMPUTE R = 10 - 4 - 3.
           MOVE R TO E
           DISPLAY "L2 " E.
           COMPUTE R = 8 / 2 * 3.
           MOVE R TO E
           DISPLAY "L3 " E.
           COMPUTE R = 10 - (4 - 3).
           MOVE R TO E
           DISPLAY "L4 " E.
           COMPUTE R = A + B * 2 ** 2 - 1.
           MOVE R TO E
           DISPLAY "L5 " E.
           COMPUTE R = A * (- B).
           MOVE R TO E
           DISPLAY "L6 " E.
           COMPUTE R = - (A + B).
           MOVE R TO E
           DISPLAY "L7 " E.
           COMPUTE R = + A * 2.
           MOVE R TO E
           DISPLAY "L8 " E.
           COMPUTE R = (A + B) * (A - B).
           MOVE R TO E
           DISPLAY "L9 " E.
           COMPUTE R = ((A + B) * 2) / 5.
           MOVE R TO E
           DISPLAY "L10 " E.
           STOP RUN.
