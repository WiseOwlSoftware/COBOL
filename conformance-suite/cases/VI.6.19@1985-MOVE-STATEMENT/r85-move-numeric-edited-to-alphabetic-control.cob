      *>--- conformance-case
      *> id: r85-move-numeric-edited-to-alphabetic-control
      *> rules: [1985-GR-VI.6.19.4-3, 1985-GR-VI.6.19.4-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-move-numeric-edited-to-alphabetic: the
      *> sending item is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MDAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC A(3).
       01  E PIC ZZ9 VALUE " 12".
       01  X PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       P1.
           MOVE X TO A.
           DISPLAY G.
           STOP RUN.
