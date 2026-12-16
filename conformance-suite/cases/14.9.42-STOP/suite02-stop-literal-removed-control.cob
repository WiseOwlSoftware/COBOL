      *>--- conformance-case
      *> id: suite02-stop-literal-removed-control
      *> rules: [FMT-14.9.42.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite02-stop-literal-removed-flagged: the
      *> program without the STOP literal statement; the run unit ends
      *> with STOP RUN alone. It displays BEFORE then AFTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2STC.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "BEFORE".
           DISPLAY "AFTER".
           STOP RUN.
