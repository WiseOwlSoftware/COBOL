      *>--- conformance-case
      *> id: suite02-memory-size-removed-control
      *> rules: [FMT-12.3.6.2, 2014-FMT-12.3.4.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite02-memory-size-removed-flagged: the
      *> program without the MEMORY SIZE clause; the OBJECT-COMPUTER
      *> paragraph names the computer alone. It displays HERE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2MEC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "HERE".
           STOP RUN.
