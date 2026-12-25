      *>--- conformance-case
      *> id: pb5085-replace-not-after-period-control
      *> rules: [1985-SR-XII.3.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XII.3.3 SR1: "It must be preceded by a separator period
      *> except when it is the first statement in a separately compiled
      *> program." The program without the violation; the control of
      *> pb5085-replace-not-after-period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZKC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE". REPLACE ==XX== BY =="B"==.
           STOP RUN.
