      *>--- conformance-case
      *> id: suite14-symbolic-national-beyond-native
      *> rules: [SR-12.3.7.3-16, 2014-SR-12.3.6.2-16,
      *>    2002-SR-12.2.6.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_symbolic_characters_in_alphabets
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR16f2: "the ordinal position specified by
      *> integer-1 shall exist in the native national character set"
      *> No national character set has 9999999 characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12PLLSE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SYMBOLIC CHARACTERS FOR NATIONAL S1 IS 9999999.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
