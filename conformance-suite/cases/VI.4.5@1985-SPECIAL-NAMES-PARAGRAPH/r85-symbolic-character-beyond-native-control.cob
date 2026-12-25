      *>--- conformance-case
      *> id: r85-symbolic-character-beyond-native-control
      *> rules: [1985-SR-VI.4.5.3-10]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR10: "The ordinal position specified by
      *> integer-1 must exist in the native character set." The program
      *> without the violation; the control of
      *> r85-symbolic-character-beyond-native.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAGC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-A IS 66.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
