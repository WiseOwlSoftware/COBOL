      *>--- conformance-case
      *> id: pb7030_relation_numeric_alnum_85
      *> rules: [1985-SR-VI.6.3.1.1.2-3, 1985-SR-VI.6.3.1.1.3-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1.2 SR3 - a noninteger numeric operand cannot be
      *> compared to a nonnumeric operand; the test shows the legal side
      *> of that line. An integer numeric operand compared with a
      *> nonnumeric one is treated as moved to an alphanumeric item of
      *> its size and compared as characters (rule 1: L1 to L3), and a
      *> noninteger is compared only with numeric operands (L4, algebraic).
      *> L1: integer 123 against "123" is equal. L2: integer 5 against
      *> "5" is equal. L3: N (PIC 9(3) VALUE 123) is not equal to "124".
      *> L4: noninteger 1.5 (PIC 9V9) against the numeric literal 1.25
      *> compares algebraically: greater.
      *> §1985:VI.6.3.1.1.3 p1 - relation tests are made only between
      *> two index-names (L5: I not equal to J after SET I TO 2, J TO 3),
      *> and an index-name and a numeric data item or literal (L6: I
      *> equal to 2; L7: J not equal to the data item K = 2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030B1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 123.
       01  X PIC X(3) VALUE "123".
       01  D PIC 9 VALUE 5.
       01  Y PIC X VALUE "5".
       01  F PIC 9V9 VALUE 1.5.
       01  K PIC 9 VALUE 2.
       01  T.
           05  TE PIC X OCCURS 4 INDEXED BY I J.
       PROCEDURE DIVISION.
       P1.
           IF N = X DISPLAY "L1 EQUAL" ELSE DISPLAY "L1 NOT".
           IF D = Y DISPLAY "L2 EQUAL" ELSE DISPLAY "L2 NOT".
           IF N NOT = "124" DISPLAY "L3 UNEQUAL" ELSE DISPLAY "L3 NOT".
           IF F > 1.25 DISPLAY "L4 GREATER" ELSE DISPLAY "L4 NOT".
           SET I TO 2.
           SET J TO 3.
           IF I NOT = J DISPLAY "L5 UNEQUAL" ELSE DISPLAY "L5 NOT".
           IF I = 2 DISPLAY "L6 EQUAL" ELSE DISPLAY "L6 NOT".
           IF J NOT = K DISPLAY "L7 UNEQUAL" ELSE DISPLAY "L7 NOT".
           STOP RUN.
