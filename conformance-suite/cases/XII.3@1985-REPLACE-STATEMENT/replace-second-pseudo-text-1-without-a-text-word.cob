      *>--- conformance-case
      *> id: replace-second-pseudo-text-1-without-a-text-word
      *> rules: [1985-SR-XII.3.3-3, 2002-SR-7.1.3.2-3,
      *>    2014-SR-7.2.3.2-3, SR-7.2.4.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: replace-second-pseudo-text-1-without-a-text-word-control
      *> source-format: fixed
      *>---
      *> §1985:XII.3.3 SR3: "Pseudo-text-1 must contain one or more
      *> text words." The first pair is right; pseudo-text-1 of the
      *> second, on the marked line, holds a space alone. A compiler
      *> that checks the first pair alone accepts it. §2023:7.2.4.3 SR3:
      *> "Pseudo-text-1 shall contain one or more text-words".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ZM2.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==ZZQ== BY ==NOWHERE==
<<                 == == BY ==NOWHERE==.
           DISPLAY "DONE".
           STOP RUN.
