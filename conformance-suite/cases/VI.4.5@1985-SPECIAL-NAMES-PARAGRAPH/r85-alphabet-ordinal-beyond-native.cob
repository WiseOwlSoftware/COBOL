      *>--- conformance-case
      *> id: r85-alphabet-ordinal-beyond-native
      *> rules: [1985-SR-VI.4.5.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-alphabet-ordinal-zero-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR4: "a. If numeric, must be unsigned integers
      *> and must have a value within the range of one through the
      *> maximum number of characters in the native character set." No
      *> character set has 2000000 characters.
      *> r85-alphabet-ordinal-zero has the other end of the range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610A3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET ALF IS 2000000.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
