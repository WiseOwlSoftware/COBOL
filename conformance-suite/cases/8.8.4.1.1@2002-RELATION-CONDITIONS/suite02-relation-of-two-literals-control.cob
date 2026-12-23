      *>--- conformance-case
      *> id: suite02-relation-of-two-literals-control
      *> rules: [2002-SR-8.8.4.1.1-p5, 2014-SR-8.8.4.1.1-p6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of suite02-relation-of-two-literals-flagged: the
      *> program with one operand a data item. It displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3RLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ONE PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
       P1.
           IF WS-ONE = 2 DISPLAY "NO".
