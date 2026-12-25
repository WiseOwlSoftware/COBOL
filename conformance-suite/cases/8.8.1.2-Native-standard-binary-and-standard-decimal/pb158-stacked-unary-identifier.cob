      *>--- conformance-case
      *> id: pb158-stacked-unary-identifier
      *> rules: [GR-8.8.1.2-4, SR-8.8.1.1-p1, 2014-SR-8.8.1.1-4,
      *>    2002-SR-8.8.1.1-4, 1985-SR-VI.6.2.3-3]
      *> flag: {kind: syntax, at: {from: 85}, why: "the general rule
      *>    refers to the table of pairs"}
      *> control: arithmetic_symbol_pairs_control
      *> source-format: fixed
      *>---
      *> The table of the combinations of symbols in arithmetic
      *> expressions (§1985:VI.6.2.3 SR3, §2002:8.8.1.1 SR4,
      *> §2014:8.8.1.1 SR4, §2023:8.8.1.1) marks the pair of a unary
      *> operator and a unary operator as invalid; §2023:8.8.1.2 GR4
      *> refers to it. It is the only such pair of the marked
      *> expression.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1PRUU.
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
<<         COMPUTE R = - - A
           MOVE R TO E
           DISPLAY E
           COMPUTE R = A * - B
           MOVE R TO E
           DISPLAY E
           COMPUTE R = ((A)) + (B)
           MOVE R TO E
           DISPLAY E
           STOP RUN.
