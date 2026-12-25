      *>--- conformance-case
      *> id: r85-picture-9-before-asterisk-control
      *> rules: [1985-SR-VI.5.9.6-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-picture-9-before-asterisk: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P859BEAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 99.99.
       PROCEDURE DIVISION.
       P1.
           MOVE 1.25 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
