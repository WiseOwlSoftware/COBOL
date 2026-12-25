      *>--- conformance-case
      *> id: 2014-SR-8_8_1_1-5-3
      *> rules: [2014-SR-8.8.1.1-5, 2002-SR-8.8.1.1-5,
      *>    GR-8.8.1.2-5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the
      *>    parentheses of an expression are read in the text"}
      *> control: 2014-SR-8_8_1_1-5-3-control
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.1 SR5 (§2002:8.8.1.1 SR5, §2023:8.8.1.2 (5)): "each
      *> left parenthesis is to the left of its corresponding right
      *> parenthesis". The expression has one of each, and the right one
      *> stands first. Fails if the parentheses are only counted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T5RV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       01 B PIC 9 VALUE 3.
       01 R PIC S9(4).
       01 E PIC -ZZ9.
       PROCEDURE DIVISION.
       P1.
<<         COMPUTE R = A ) + ( B.
           MOVE R TO E
           DISPLAY "R=" E
           STOP RUN.
