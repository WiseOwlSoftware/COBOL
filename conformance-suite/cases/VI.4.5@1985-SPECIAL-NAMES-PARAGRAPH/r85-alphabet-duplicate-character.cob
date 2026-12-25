      *>--- conformance-case
      *> id: r85-alphabet-duplicate-character
      *> rules: [1985-SR-VI.4.5.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-alphabet-duplicate-character-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR3: "If the literal phrase of the ALPHABET
      *> clause is specified, a given character must not be specified
      *> more than once in that clause." The character A is in "ABC"
      *> and is specified again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAMF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET ALF IS "ABC", "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
