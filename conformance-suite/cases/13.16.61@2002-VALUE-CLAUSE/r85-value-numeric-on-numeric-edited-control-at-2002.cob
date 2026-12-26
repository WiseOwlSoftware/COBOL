      *>--- conformance-case
      *> id: r85-value-numeric-on-numeric-edited-control-at-2002
      *> rules: [2002-SR-13.16.61.2-4, 2014-SR-13.18.63.2-4]
      *> accept: [2002, 2014]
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
