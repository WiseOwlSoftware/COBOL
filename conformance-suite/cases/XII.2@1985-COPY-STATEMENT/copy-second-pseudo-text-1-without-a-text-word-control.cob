      *>--- conformance-case
      *> id: copy-second-pseudo-text-1-without-a-text-word-control
      *> rules: [1985-SR-XII.2.3-3, 2014-SR-7.2.2.2-6,
      *>    2002-SR-7.1.2.2-6, SR-7.2.3.3-6]
      *> accept: {from: 85}
      *> files: [CPY233.cpy]
      *> source-format: fixed
      *>---
      *> The control of
      *> copy-second-pseudo-text-1-without-a-text-word.
      *> §1985:XII.2.3 SR3: "Pseudo-text-1 must contain one or more
      *> text words." Each pseudo-text-1 holds one text word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZC2C.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY CPY233 REPLACING ==ZZQ== BY ==NOWHERE==
                   ==ZZR== BY ==NOWHERE==.
           STOP RUN.
