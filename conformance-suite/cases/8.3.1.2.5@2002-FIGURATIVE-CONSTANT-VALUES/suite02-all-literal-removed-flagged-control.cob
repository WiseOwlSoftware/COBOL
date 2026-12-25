      *>--- conformance-case
      *> id: suite02-all-literal-removed-flagged-control
      *> rules: [2002-SR-8.3.1.2.5.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of suite02-all-literal-removed-flagged: the same
      *> program with an ALL literal of one character, which
      *> §2002:8.3.1.2.5.2 SR3 permits with a numeric item. The move is
      *> the same archaic element (§2002:G.1 item 2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2ALF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  N PIC 9(4).
       PROCEDURE DIVISION.
       P0.
<<         MOVE ALL "1" TO N.
           DISPLAY R.
           STOP RUN.
