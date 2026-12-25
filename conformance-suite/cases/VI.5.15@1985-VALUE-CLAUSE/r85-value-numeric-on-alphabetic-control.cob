      *>--- conformance-case
      *> id: r85-value-numeric-on-alphabetic-control
      *> rules: [1985-GR-VI.5.15.4-1, 2002-SR-13.16.61.2-4,
      *>    2014-SR-13.18.63.2-4, SR-13.18.63.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of r85-value-numeric-on-alphabetic and
      *> r85-value-numeric-on-alphanumeric-edited: the literals are
      *> nonnumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VNAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AL PIC AAA VALUE "ABC".
       01  XE PIC XBX VALUE "1 2".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "[" AL "][" XE "]".
           STOP RUN.
