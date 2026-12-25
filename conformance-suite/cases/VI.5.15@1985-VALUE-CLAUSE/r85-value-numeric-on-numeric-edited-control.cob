      *>--- conformance-case
      *> id: r85-value-numeric-on-numeric-edited-control
      *> rules: [1985-GR-VI.5.15.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-value-numeric-on-numeric-edited: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VNEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC ZZ9 VALUE " 12".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "[" E "]".
           STOP RUN.
