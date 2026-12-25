      *>--- conformance-case
      *> id: r85-alphabet-literal-signed
      *> rules: [1985-SR-VI.4.5.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-alphabet-literal-signed-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR4: "a. If numeric, must be unsigned integers
      *> and must have a value within the range of one through the
      *> maximum number of characters in the native character set." The
      *> literal +1 has a sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAOF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET ALF IS +1 ALSO 4.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
