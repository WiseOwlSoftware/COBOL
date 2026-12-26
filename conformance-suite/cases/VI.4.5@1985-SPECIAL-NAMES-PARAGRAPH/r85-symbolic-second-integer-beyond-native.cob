      *>--- conformance-case
      *> id: r85-symbolic-second-integer-beyond-native
      *> rules: [1985-SR-VI.4.5.3-10]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_4_5_3-7-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR10: "The ordinal position specified by
      *> integer-1 must exist in the native character set." The clause
      *> has two of them: 66 is a position of the set, and no character
      *> set has 2000000 characters. Fails if only the first integer is
      *> compared with the size of the set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85SY2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SYMBOLIC CHARACTERS SYM-A SYM-B ARE 66 2000000.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
