      *>--- conformance-case
      *> id: suite02-blank-when-zero-signed-control
      *> rules: [2002-SR-13.16.8.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite02-blank-when-zero-signed-flagged: the
      *> program with the item's picture without the symbol S. It
      *> displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2BWC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N2 PIC 9(4)
           BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
