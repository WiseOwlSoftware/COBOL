      *>--- conformance-case
      *> id: suite02-segment-limit-removed-control
      *> rules: [FMT-12.3.6.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite02-segment-limit-removed-flagged: the
      *> program without the SEGMENT-LIMIT clause; the OBJECT-COMPUTER
      *> paragraph names the computer alone. It displays HERE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2SLC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "HERE".
           STOP RUN.
