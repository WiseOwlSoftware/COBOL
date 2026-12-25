      *>--- conformance-case
      *> id: national_alphabet_for_the_alphanumeric_sequence
      *> rules: [2002-SR-12.2.5.2-1, 2014-SR-12.3.5.2-1,
      *>    SR-12.3.6.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: national_alphabet_for_the_alphanumeric_control
      *> source-format: fixed
      *>---
      *> §2023:12.3.6.3 SR1 (§2014:12.3.5.2 SR1, §2002:12.2.5.2 SR1):
      *> "Alphabet-name-1 shall reference an alphabet that defines an
      *> alphanumeric collating sequence". AL defines a national one,
      *> and the FOR ALPHANUMERIC phrase names it. Fails if the class of
      *> the alphabet is checked only in the form without FOR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHCLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
<<         PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS AL.
       SPECIAL-NAMES.
           ALPHABET AL FOR NATIONAL IS N"B" N"A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
