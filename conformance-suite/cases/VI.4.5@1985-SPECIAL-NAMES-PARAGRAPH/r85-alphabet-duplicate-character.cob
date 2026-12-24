      *>--- conformance-case
      *> id: r85-alphabet-duplicate-character
      *> rules: [1985-SR-VI.4.5.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.4.5.3 SR3: "If the literal phrase of the ALPHABET
      *> clause is specified, a given character must not be specified
      *> more than once in that clause."
      *> The character A is in "A" THROUGH "Z" and is specified again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALF IS "A" THROUGH "Z", "A".
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
