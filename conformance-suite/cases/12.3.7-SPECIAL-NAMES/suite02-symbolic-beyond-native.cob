      *>--- conformance-case
      *> id: suite02-symbolic-beyond-native
      *> rules: [2002-SR-12.2.6.2-16, 2014-SR-12.3.6.2-16,
      *>    SR-12.3.7.3-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_symbolic_characters_in_alphabets
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR16e.2, §2014:12.3.6.2 SR16e.2 and
      *> §2023:12.3.7.3 SR16e.2: "When the IN phrase is not
      *> specified, the ordinal position specified by integer-1 shall
      *> exist in the native alphanumeric character set."
      *> No character set of either class has 9999999 characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SBN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SYMBOLIC CHARACTERS S1 IS 9999999.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
