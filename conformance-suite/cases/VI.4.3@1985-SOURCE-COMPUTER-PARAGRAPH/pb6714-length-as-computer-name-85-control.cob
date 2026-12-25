      *>--- conformance-case
      *> id: pb6714-length-as-computer-name-85-control
      *> rules: [1985-SR-VI.4.3.3-1, 1985-SR-IV.4.2.2.1-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb6714-length-as-computer-name-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6714LN-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "OK".
           STOP RUN.
