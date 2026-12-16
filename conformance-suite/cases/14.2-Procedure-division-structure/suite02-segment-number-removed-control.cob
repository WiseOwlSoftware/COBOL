      *>--- conformance-case
      *> id: suite02-segment-number-removed-control
      *> rules: [FMT-14.2.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite02-segment-number-removed-flagged: the
      *> program without the segment-number of a section header; the
      *> section header carries no segment-number. It displays HERE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2SEC.
       PROCEDURE DIVISION.
       S1 SECTION.
       P0.
           DISPLAY "HERE".
           STOP RUN.
