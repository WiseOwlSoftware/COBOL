      *>--- conformance-case
      *> id: suite02-all-literal-removed-control
      *> rules: [SR-8.3.3.6.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite02-all-literal-removed-flagged: the
      *> program without the multi-character ALL literal moved to a
      *> numeric item; the receiver is alphanumeric, so the
      *> multi-character ALL literal is legal. It displays 1212.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2ALK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4).
       PROCEDURE DIVISION.
       P0.
           MOVE ALL "12" TO A.
           DISPLAY A.
           STOP RUN.
