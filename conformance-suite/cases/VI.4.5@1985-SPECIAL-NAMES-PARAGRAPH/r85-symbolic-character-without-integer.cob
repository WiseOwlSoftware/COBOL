      *>--- conformance-case
      *> id: r85-symbolic-character-without-integer
      *> rules: [1985-SR-VI.4.5.3-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.4.5.3 SR8: "The relationship between each
      *> symbolic-character-1 and the corresponding integer-1 is by
      *> position in the SYMBOLIC CHARACTERS clause. The first
      *> symbolic-character-1 is paired with the first integer-1; the
      *> second symbolic-character-1 is paired with the second
      *> integer-1; and so on."
      *> SC2 follows both integers and has none to be paired with.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SC1 66 67 SC2.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
