      *>--- conformance-case
      *> id: suite02-class-national-beyond-alphabet
      *> rules: [2002-SR-12.2.6.2-17, 2014-SR-12.3.6.2-17,
      *>    SR-12.3.7.3-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_class_clause_for_phrase
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR17c.2, §2014:12.3.6.2 SR17c.2 and
      *> §2023:12.3.7.3 SR17c.2: "Literal-5, if numeric,
      *> shall be an unsigned integer and shall have a value within the
      *> range of one through" the number of characters of the set
      *> that alphabet-name-4 of the IN phrase references.
      *> No character set of either class has 9999999 characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02CNA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AN FOR NATIONAL IS NATIVE
<<         CLASS C1 FOR NATIONAL IS 9999999 IN AN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
