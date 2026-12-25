      *>--- conformance-case
      *> id: r85-replace-off-not-after-period
      *> rules: [1985-SR-XII.3.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-replace-off-not-after-period-control
      *> source-format: fixed
      *>---
      *> §1985:XII.3.3 SR1: "It must be preceded by a separator period
      *> except when it is the first statement in a separately compiled
      *> program." The REPLACE statement of format 2 follows a literal
      *> and a space.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85OFPF.
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY "DONE" REPLACE OFF.
           STOP RUN.
