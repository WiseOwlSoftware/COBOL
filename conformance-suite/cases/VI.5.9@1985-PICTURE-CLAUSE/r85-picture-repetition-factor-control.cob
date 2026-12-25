      *>--- conformance-case
      *> id: r85-picture-repetition-factor-control
      *> rules: [1985-GR-VI.5.9.4-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-picture-repetition-factor-zero and
      *> r85-picture-repetition-factor-signed: the integer is 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85RPFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO W.
           DISPLAY "[" W "]".
           STOP RUN.
