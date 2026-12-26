      *>--- conformance-case
      *> id: constant_literal_expression_and_duplicate
      *> rules: [SR-13.10.3-6, SR-13.10.3-9, 2002-SR-13.9.2-6,
      *>    2002-SR-13.9.2-9, 2014-SR-13.10.2-6, 2014-SR-13.10.2-9,
      *>    FMT-13.10.2, 2014-GR-13.10.3-6, GR-13.10.4-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.10.2 SR6: "Neither literal-1 nor any of the literals
      *> in arithmetic-expression-1 shall be a figurative constant."
      *> C-TEXT and the terms of C-SIZE are literals of the other kind.
      *> §2014:13.10.2 SR9 lets a constant-name be defined twice when
      *> the two constant entries have the same specification. C-TEXT,
      *> C-SIZE and C-WIDE are each written twice, a literal, an
      *> arithmetic expression and a length, and stand for one value.
      *> C-SIZE is 2 + 3 = 5, so W-A holds ABC and two spaces. C-LESS
      *> is 5 - 1 = 4. C-WIDE is the length of W-A, 5.
      *> Fails if a duplicate is refused, or a constant has another
      *> value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTDUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C-TEXT CONSTANT AS "ABC".
       01  C-SIZE CONSTANT AS 2 + 3.
       01  C-LESS CONSTANT AS C-SIZE - 1.
       01  C-TEXT CONSTANT AS "ABC".
       01  C-SIZE CONSTANT AS 2 + 3.
       01  W-A    PIC X(C-SIZE) VALUE C-TEXT.
       01  C-WIDE CONSTANT AS LENGTH OF W-A.
       01  C-WIDE CONSTANT AS LENGTH OF W-A.
       01  W-B    PIC X(C-LESS) VALUE ALL "*".
       01  W-C    PIC X(C-WIDE) VALUE ALL "+".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" W-A "]"
           DISPLAY "[" W-B "]"
           DISPLAY "[" W-C "]"
           DISPLAY "[" C-TEXT "]"
           STOP RUN.
