      *>--- conformance-case
      *> id: suite02-symbolic-beyond-national-alphabet
      *> rules: [2002-SR-12.2.6.2-16, 2014-SR-12.3.6.2-16,
      *>    SR-12.3.7.3-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_symbolic_characters_in_alphabets
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR16f.1, §2014:12.3.6.2 SR16f.1 and
      *> §2023:12.3.7.3 SR16f.1: "the ordinal position
      *> specified by integer-1 shall exist in that character set", the
      *> one that alphabet-name-3 of the IN phrase references.
      *> No character set of either class has 9999999 characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SBA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AN FOR NATIONAL IS NATIVE
<<         SYMBOLIC CHARACTERS FOR NATIONAL S1 IS 9999999 IN AN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
