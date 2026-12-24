      *>--- conformance-case
      *> id: suite02-pseudo-text-directive-line-control
      *> rules: [2002-SR-7.1.3.2-11]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of suite02-pseudo-text-directive-line-flagged: the
      *> program with that line holding text words, no directive
      *> indicator. It displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3PTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "OK".
       PROCEDURE DIVISION.
           REPLACE ==NEVERMATCHED
           ABC X
           == BY ==MOVE "HIT" TO W==.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
