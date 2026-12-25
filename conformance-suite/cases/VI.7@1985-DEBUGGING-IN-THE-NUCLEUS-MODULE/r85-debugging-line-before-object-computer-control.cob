      *>--- conformance-case
      *> id: r85-debugging-line-before-object-computer-control
      *> rules: [1985-SR-VI.7.3-p5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-debugging-line-before-object-computer: the
      *> paragraph stands in a line that is no debugging line. The
      *> debugging line marked here is permitted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85DBOCC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RUN".
<<    D    DISPLAY "DEBUGGING LINE".
           STOP RUN.
