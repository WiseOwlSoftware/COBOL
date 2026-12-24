      *>--- conformance-case
      *> id: suite14-symbolic-beyond-iso-646
      *> rules: [SR-12.3.7.3-16, 2014-SR-12.3.6.2-16,
      *>    2002-SR-12.2.6.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_symbolic_characters_in_alphabets
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR16e1: "the ordinal position specified by
      *> integer-1 shall exist in that character set"
      *> ISO/IEC 646 has 128 characters, so position 129 of STANDARD-1
      *> does not exist.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WUUM5D2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1
<<         SYMBOLIC CHARACTERS S1 IS 129 IN AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
