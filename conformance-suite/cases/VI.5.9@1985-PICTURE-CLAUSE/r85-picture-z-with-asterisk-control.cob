      *>--- conformance-case
      *> id: r85-picture-z-with-asterisk-control
      *> rules: [1985-GR-VI.5.9.5-3, 1985-GR-VI.5.9.5-9]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-picture-z-with-asterisk: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85ZASTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC ZZZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
