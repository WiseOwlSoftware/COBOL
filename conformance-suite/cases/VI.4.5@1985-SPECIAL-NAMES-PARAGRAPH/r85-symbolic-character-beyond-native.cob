      *>--- conformance-case
      *> id: r85-symbolic-character-beyond-native
      *> rules: [1985-SR-VI.4.5.3-10]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-symbolic-character-beyond-native-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR10: "The ordinal position specified by
      *> integer-1 must exist in the native character set." No
      *> character set has 2000000 characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAGF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SYMBOLIC CHARACTERS SYM-A IS 2000000.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
