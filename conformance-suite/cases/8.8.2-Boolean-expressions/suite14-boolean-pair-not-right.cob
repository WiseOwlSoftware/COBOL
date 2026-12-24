      *>--- conformance-case
      *> id: suite14-boolean-pair-not-right
      *> rules: [2002-SR-8.8.2-5, 2014-SR-8.8.2-5, SR-8.8.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_boolean_symbol_pairs_control
      *> source-format: fixed
      *>---
      *> The table of §2014:8.8.2 SR5 (§2002:8.8.2 SR5, §2023:8.8.2
      *> SR6) marks the pair of B-NOT and a right parenthesis as not
      *> permissible. It is the only such pair of the marked
      *> expression.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W00B4879.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 1(4) VALUE B"1100".
       01  B PIC 1(4) VALUE B"1010".
       01  C PIC 1(4) VALUE B"0001".
       01  R PIC 1(4).
       01  X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE R = (A B-AND B-NOT) B-OR C
           MOVE R TO X
           DISPLAY X
           COMPUTE R = B-NOT (B B-OR C) B-AND A
           MOVE R TO X
           DISPLAY X
           STOP RUN.
