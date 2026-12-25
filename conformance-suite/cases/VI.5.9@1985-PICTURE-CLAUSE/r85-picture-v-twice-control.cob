      *>--- conformance-case
      *> id: r85-picture-v-twice-control
      *> rules: [1985-GR-VI.5.9.4-7, 1985-GR-VI.5.9.4-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-picture-v-twice: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VTWOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9V99.
       01  E PIC 9.99.
       PROCEDURE DIVISION.
       P1.
           MOVE 1.25 TO N.
           MOVE N TO E.
           DISPLAY "[" E "]".
           STOP RUN.
