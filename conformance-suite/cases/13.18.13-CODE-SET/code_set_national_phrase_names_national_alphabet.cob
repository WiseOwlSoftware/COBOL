      *>--- conformance-case
      *> id: code_set_national_phrase_names_national_alphabet
      *> rules: [SR-13.18.13.3-2, 2014-SR-13.18.13.2-2,
      *>    2002-SR-13.16.13.2-2]
      *> accept: {from: 2002}
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §2023:13.18.13.3 SR2: "Alphabet-name-2 shall reference an
      *> alphabet that defines a national coded character set."
      *> The control of
      *> code-set-national-phrase-names-alphanumeric-alphabet: the same
      *> program with the violation removed (alphabet-name-2 references
      *> a national coded character set).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C101.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-ONE IS STANDARD-1
           ALPHABET A-NAT FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c5k002.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET FOR NATIONAL IS A-NAT.
       01  R PIC N(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
