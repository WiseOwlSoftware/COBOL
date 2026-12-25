      *>--- conformance-case
      *> id: replace-second-pseudo-text-1-without-a-text-word-control
      *> rules: [1985-SR-XII.3.3-3, 2002-SR-7.1.3.2-3,
      *>    2014-SR-7.2.3.2-3, SR-7.2.4.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> replace-second-pseudo-text-1-without-a-text-word.
      *> §1985:XII.3.3 SR3: "Pseudo-text-1 must contain one or more
      *> text words." Each pseudo-text-1 holds one text word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZM2C.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==ZZQ== BY ==NOWHERE==
                   ==ZZR== BY ==NOWHERE==.
           DISPLAY "DONE".
           STOP RUN.
