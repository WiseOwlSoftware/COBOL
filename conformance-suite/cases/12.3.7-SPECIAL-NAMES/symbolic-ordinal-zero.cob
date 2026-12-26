      *>--- conformance-case
      *> id: symbolic-ordinal-zero
      *> rules: [SR-12.3.7.3-16, 2014-SR-12.3.6.2-16,
      *>    2002-SR-12.2.6.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_symbolic_characters_in_alphabets
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR16 e 2 (§2014:12.3.6.2 SR16 e 2,
      *> §2002:12.2.6.2 SR16 e 2): "When the IN phrase is not
      *> specified, the ordinal position specified by integer-1
      *> shall exist in the native alphanumeric character set." The
      *> first position is 1, so the position 0 does not exist.
      *> Fails if a compiler checks the upper end only. (An integer
      *> of a general format is never zero unless the rules allow
      *> it, so no program breaks this end of the range alone.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108TD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SYMBOLIC CHARACTERS S1 IS 0.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
