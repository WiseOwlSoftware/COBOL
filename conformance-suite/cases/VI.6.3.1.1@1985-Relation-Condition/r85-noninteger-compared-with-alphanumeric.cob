      *>--- conformance-case
      *> id: r85-noninteger-compared-with-alphanumeric
      *> rules: [1985-SR-VI.6.3.1.1.2-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-noninteger-compared-with-alphanumeric-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1.2 rule 3: "A noninteger numeric operand
      *> cannot be compared to a nonnumeric operand."
      *> A has a decimal place and X is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85RNIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9V9 VALUE 1.5.
       01  I PIC 99 VALUE 15.
       01  X PIC XX VALUE "15".
       PROCEDURE DIVISION.
       P1.
<<         IF A = X DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
