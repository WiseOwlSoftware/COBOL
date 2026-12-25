      *>--- conformance-case
      *> id: suite02-class-national-signed-ordinal
      *> rules: [2002-SR-12.2.6.2-17, 2014-SR-12.3.6.2-17,
      *>    SR-12.3.7.3-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_class_clause_for_phrase
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR17c.2, §2014:12.3.6.2 SR17c.2 and
      *> §2023:12.3.7.3 SR17c.2: "Literal-5, if numeric,
      *> shall be an unsigned integer". +5 has a sign; its value, 5, is
      *> within the range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02CSN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CLASS C1 FOR NATIONAL IS +5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
