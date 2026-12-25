      *>--- conformance-case
      *> id: r85-replace-off-without-period
      *> rules: [1985-SR-XII.3.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-replace-off-without-period-control
      *> source-format: fixed
      *>---
      *> §1985:XII.3.3 SR2: "A REPLACE statement must be terminated by a
      *> separator period." No separator period follows OFF; the period
      *> of the line ends the DISPLAY statement.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85OFWF.
       PROCEDURE DIVISION.
       MAIN-P.
<<         REPLACE OFF DISPLAY "DONE".
           STOP RUN.
