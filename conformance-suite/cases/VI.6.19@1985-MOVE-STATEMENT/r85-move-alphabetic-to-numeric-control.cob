      *>--- conformance-case
      *> id: r85-move-alphabetic-to-numeric-control
      *> rules: [1985-GR-VI.6.19.4-3, 1985-GR-VI.6.19.4-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-move-alphabetic-to-numeric: the sending
      *> item is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MANC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N PIC 9(3).
       01  S PIC A(3) VALUE "ABC".
       01  X PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
       P1.
           MOVE X TO N.
           DISPLAY G.
           STOP RUN.
