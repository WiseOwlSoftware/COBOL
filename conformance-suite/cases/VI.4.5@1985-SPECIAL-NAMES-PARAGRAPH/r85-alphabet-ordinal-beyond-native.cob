      *>--- conformance-case
      *> id: r85-alphabet-ordinal-beyond-native
      *> rules: [1985-SR-VI.4.5.3-4, 1985-GR-VI.4.5.4-4]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the literal is in the text"}
      *> control: r85-alphabet-ordinal-zero-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR4: "a. If numeric, must be unsigned integers
      *> and must have a value within the range of one through the
      *> maximum number of characters in the native character set."
      *> §1985:VI.4.5.4 GR4 says of the value of a numeric literal that
      *> it "must not exceed the value which represents the number of
      *> characters in the native character set." No character set has
      *> 2000000 characters. Fails if the ordinal is accepted, or taken
      *> modulo the size of the set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAQF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET ALF IS 2000000.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
