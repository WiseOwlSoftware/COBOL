      *>--- conformance-case
      *> id: r85-debugging-line-before-object-computer
      *> rules: [1985-SR-VI.7.3-p5]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-debugging-line-before-object-computer-control
      *> source-format: fixed
      *>---
      *> §1985:VI.7.3: "A debugging line is only permitted in the
      *> separately compiled program after the OBJECT-COMPUTER
      *> paragraph."
      *> The SOURCE-COMPUTER paragraph stands in a debugging line.
      *> Without that line the program is a correct one too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85DBOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
<<    DSOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RUN".
      D    DISPLAY "DEBUGGING LINE".
           STOP RUN.
