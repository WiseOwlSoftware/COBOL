      *>--- conformance-case
      *> id: suite02-class-beyond-alphabet
      *> rules: [2002-SR-12.2.6.2-17, 2014-SR-12.3.6.2-17,
      *>    SR-12.3.7.3-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_class_clause_for_phrase
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR17b.2, §2014:12.3.6.2 SR17b.2 and
      *> §2023:12.3.7.3 SR17b.2: "Literal-5, if numeric,
      *> shall be an unsigned integer and shall have a value within the
      *> range of one through" the number of characters of the set
      *> that alphabet-name-4 of the IN phrase references. STANDARD-1
      *> has 128 characters (ISO/IEC 646).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02CBA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1
<<         CLASS C1 IS 129 IN AL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
