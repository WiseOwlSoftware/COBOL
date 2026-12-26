      *>--- conformance-case
      *> id: copy-second-pseudo-text-1-without-a-text-word
      *> rules: [1985-SR-XII.2.3-3, 2014-SR-7.2.2.2-6,
      *>    2002-SR-7.1.2.2-6, SR-7.2.3.3-6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: copy-second-pseudo-text-1-without-a-text-word-control
      *> files: [CPY233.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.3 SR3: "Pseudo-text-1 must contain one or more
      *> text words." The first pair is right; pseudo-text-1 of the
      *> second, on the marked line, holds a space alone. A compiler
      *> that checks the first pair alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZC2.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY CPY233 REPLACING ==ZZQ== BY ==NOWHERE==
<<                 == == BY ==NOWHERE==.
           STOP RUN.
