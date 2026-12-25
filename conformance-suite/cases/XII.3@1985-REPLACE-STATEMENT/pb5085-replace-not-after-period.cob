      *>--- conformance-case
      *> id: pb5085-replace-not-after-period
      *> rules: [1985-SR-XII.3.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5085-replace-not-after-period-control
      *> source-format: fixed
      *>---
      *> §1985:XII.3.3 SR1: "It must be preceded by a separator period
      *> except when it is the first statement in a separately compiled
      *> program." The REPLACE statement follows a literal and a space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZKF.
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY "DONE" REPLACE ==XX== BY =="B"==.
           STOP RUN.
