      *>--- conformance-case
      *> id: code_set_alphanumeric_phrase_names_alphanumeric_alphabet
      *> rules: [SR-13.18.13.3-1, 2014-SR-13.18.13.2-1,
      *>    2002-SR-13.16.13.2-1]
      *> accept: {from: 2002}
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §2023:13.18.13.3 SR1: "Alphabet-name-1 shall reference an
      *> alphabet that defines an alphanumeric coded character set."
      *> The control of
      *> code-set-alphanumeric-phrase-names-national-alphabet: the same
      *> program with the violation removed (alphabet-name-1 references
      *> an alphanumeric coded character set).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C100.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-ONE IS STANDARD-1
           ALPHABET A-NAT FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c5k001.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET FOR ALPHANUMERIC IS A-ONE.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
