      *>--- conformance-case
      *> id: r85-move-numeric-to-alphabetic-control
      *> rules: [1985-GR-VI.6.19.4-3, 1985-GR-VI.6.19.4-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-move-numeric-to-alphabetic: the sending
      *> item is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MNAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC A(3).
       01  N PIC 9(3) VALUE 123.
       01  X PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       P1.
           MOVE X TO A.
           DISPLAY G.
           STOP RUN.
