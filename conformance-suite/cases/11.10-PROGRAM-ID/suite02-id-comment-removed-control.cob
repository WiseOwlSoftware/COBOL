      *>--- conformance-case
      *> id: suite02-id-comment-removed-control
      *> rules: [FMT-11.10.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite02-id-comment-removed-flagged: the
      *> program without the AUTHOR paragraph; the identification
      *> division holds the PROGRAM-ID paragraph alone. It displays
      *> HERE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2AUC.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "HERE".
           STOP RUN.
