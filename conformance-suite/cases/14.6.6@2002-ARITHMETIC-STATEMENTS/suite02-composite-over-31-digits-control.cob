      *>--- conformance-case
      *> id: suite02-composite-over-31-digits-control
      *> rules: [2002-SR-14.6.6-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of suite02-composite-over-31-digits-flagged: the
      *> program with F18 of 13 fractional digits, so the composite
      *> holds 31 digits. It displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3CMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F18 PIC V9(13).
       01  R18 PIC 9(18).
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
       P1.
           MULTIPLY F18 BY R18.
