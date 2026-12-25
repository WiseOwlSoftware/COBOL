      *>--- conformance-case
      *> id: r85-class-ordinal-beyond-native
      *> rules: [1985-SR-VI.4.5.3-11]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-class-ordinal-zero-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR11: "a. If numeric, must be unsigned integers
      *> and must have a value within the range of one through the
      *> maximum number of characters in the native character set." No
      *> character set has 2000000 characters. r85-class-ordinal-zero
      *> has the other end of the range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610C1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CLASS CLS-1 IS 2000000.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
