      *>--- conformance-case
      *> id: r85-arithmetic-nonnumeric-literal-control
      *> rules: [1985-SR-VI.6.2.1-p2, 2002-SR-8.8.1-p1,
      *>    2014-SR-8.8.1-p1, SR-8.8.1.1-p1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of r85-arithmetic-nonnumeric-literal: the literal
      *> is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85AENLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B PIC 9.
       01  B-E PIC X.
       PROCEDURE DIVISION.
       P1.
           COMPUTE B = 1 + 5.
           MOVE B TO B-E.
           DISPLAY B-E.
           STOP RUN.
