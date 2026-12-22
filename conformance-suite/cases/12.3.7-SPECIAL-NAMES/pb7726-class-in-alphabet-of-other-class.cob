      *>--- conformance-case
      *> id: pb7726-class-in-alphabet-of-other-class
      *> rules: [2002-SR-12.2.6.2-17, SR-12.3.7.3-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7726_conforming_twins
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR17b.1, §2014:12.3.6.2 SR17b.1 and
      *> §2023:12.3.7.3 SR17b.1: "When the IN phrase is specified,
      *> alphabet-name-4 shall reference an alphabet that defines an
      *> alphanumeric character set."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NATIONAL-SET FOR NATIONAL IS NATIVE
<<         CLASS LETTER-A IS "A" IN NATIONAL-SET.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END".
           STOP RUN.
