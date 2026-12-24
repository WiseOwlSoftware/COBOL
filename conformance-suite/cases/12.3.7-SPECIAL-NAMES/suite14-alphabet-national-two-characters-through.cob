      *>--- conformance-case
      *> id: suite14-alphabet-national-two-characters-through
      *> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14,
      *>    2002-SR-12.2.6.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_alphabet_national_literal_phrases
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR14c3: "Each national literal, when a THROUGH
      *> or ALSO phrase is specified, shall be one character in length."
      *> A national literal phrase specifies a two-character literal
      *> with THROUGH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1WUOLQ0.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET NA FOR NATIONAL IS N"AB" THRU N"C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
