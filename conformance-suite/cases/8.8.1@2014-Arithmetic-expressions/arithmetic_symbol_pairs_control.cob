      *>--- conformance-case
      *> id: arithmetic_symbol_pairs_control
      *> rules: [SR-8.8.1.1-p1, 2014-SR-8.8.1.1-4, 2002-SR-8.8.1.1-4,
      *>    1985-SR-VI.6.2.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The table of the combinations of symbols in arithmetic
      *> expressions (§1985:VI.6.2.3 SR3, §2002:8.8.1.1 SR4,
      *> §2014:8.8.1.1 SR4, §2023:8.8.1.1). Each pair of adjacent
      *> symbols in the five expressions is one that the table marks as
      *> permissible, among them a unary operator after a binary one, a
      *> left parenthesis after a left one and a right parenthesis
      *> after a right one.
      *> A is 2 and B is 3: 2 * 3 is 6, (2 + 3) * 3 is 15, - 2 is -2, 2
      *> * - 3 is -6, 2 + 3 is 5.
      *> The control of the refusals of the pairs that the table marks
      *> as invalid. Fails if one of the pairs is refused or an
      *> expression has another value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1SYMPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 2.
       01  B PIC 9 VALUE 3.
       01  R PIC S9(3).
       01  E PIC +9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = A * B
           MOVE R TO E
           DISPLAY E
           COMPUTE R = (A + B) * B
           MOVE R TO E
           DISPLAY E
           COMPUTE R = - A
           MOVE R TO E
           DISPLAY E
           COMPUTE R = A * - B
           MOVE R TO E
           DISPLAY E
           COMPUTE R = ((A)) + (B)
           MOVE R TO E
           DISPLAY E
           STOP RUN.
