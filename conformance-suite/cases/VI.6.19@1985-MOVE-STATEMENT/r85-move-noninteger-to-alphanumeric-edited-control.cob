      *>--- conformance-case
      *> id: r85-move-noninteger-to-alphanumeric-edited-control
      *> rules: [1985-GR-VI.6.19.4-3, 1985-GR-VI.6.19.4-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-move-noninteger-to-alphanumeric-edited: the
      *> sending item is an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MDEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9V9 VALUE 1.5.
       01  I PIC 99 VALUE 15.
       01  R PIC X/X.
       PROCEDURE DIVISION.
       P1.
           MOVE I TO R.
           DISPLAY R.
           STOP RUN.
