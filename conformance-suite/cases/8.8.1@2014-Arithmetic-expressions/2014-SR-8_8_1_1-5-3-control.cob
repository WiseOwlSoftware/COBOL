      *>--- conformance-case
      *> id: 2014-SR-8_8_1_1-5-3-control
      *> rules: [2014-SR-8.8.1.1-5, 2002-SR-8.8.1.1-5,
      *>    GR-8.8.1.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-8_8_1_1-5-3: each left parenthesis is
      *> to the left of its right one. 2 + 3 = 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T5RVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       01 B PIC 9 VALUE 3.
       01 R PIC S9(4).
       01 E PIC -ZZ9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = (A) + (B).
           MOVE R TO E
           DISPLAY "R=" E
           STOP RUN.
