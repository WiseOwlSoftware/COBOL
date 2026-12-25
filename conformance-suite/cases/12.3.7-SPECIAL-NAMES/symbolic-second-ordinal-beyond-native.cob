      *>--- conformance-case
      *> id: symbolic-second-ordinal-beyond-native
      *> rules: [SR-12.3.7.3-16, 2014-SR-12.3.6.2-16,
      *>    2002-SR-12.2.6.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_symbolic_characters_in_alphabets
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR16 e 2: "When the IN phrase is not specified,
      *> the ordinal position specified by integer-1 shall exist in the
      *> native alphanumeric character set." The same sentence stands in
      *> §2014:12.3.6.2 and §2002:12.2.6.2.
      *> The first integer of the clause is a position of the set; no
      *> alphanumeric character set has the second. Fails if only the
      *> first integer is compared with the size of the set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYMORD2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SYMBOLIC CHARACTERS S1 S2 ARE 66 9999999.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
