      *>--- conformance-case
      *> id: r85-symbolic-character-position-zero
      *> rules: [1985-SR-VI.4.5.3-10]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-symbolic-character-beyond-native-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR10: "The ordinal position specified by
      *> integer-1 must exist in the native character set." The first
      *> position is 1, so the position 0 does not exist. A compiler
      *> that checks the upper end only accepts the program. (An
      *> integer of a general format is never zero unless the rules
      *> allow it, so no program breaks this end of the range alone.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610S2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SYMBOLIC CHARACTERS SYM-A IS 0.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
