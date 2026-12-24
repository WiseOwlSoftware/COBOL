      *>--- conformance-case
      *> id: suite14-alphabet-national-alphanumeric-literal
      *> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14,
      *>    2002-SR-12.2.6.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_alphabet_national_literal_phrases
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR14c2: "Each noninteger literal shall be a
      *> national literal."
      *> A national literal phrase specifies an alphanumeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13L4LX5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET NA FOR NATIONAL IS "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
