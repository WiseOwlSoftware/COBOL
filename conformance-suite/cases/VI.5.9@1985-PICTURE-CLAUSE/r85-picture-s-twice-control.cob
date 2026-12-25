      *>--- conformance-case
      *> id: r85-picture-s-twice-control
      *> rules: [1985-GR-VI.5.9.4-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-picture-s-twice: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85STWOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC S99.
       01  E PIC 99-.
       PROCEDURE DIVISION.
       P1.
           MOVE -7 TO N.
           MOVE N TO E.
           DISPLAY "[" E "]".
           STOP RUN.
