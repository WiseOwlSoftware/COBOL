      *>--- conformance-case
      *> id: code-set-alphanumeric-phrase-names-national-alphabet
      *> rules: [SR-13.18.13.3-1, 2014-SR-13.18.13.2-1,
      *>    2002-SR-13.16.13.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: code_set_alphanumeric_phrase_names_alphanumeric_alphabet
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §2023:13.18.13.3 SR1: "Alphabet-name-1 shall reference an
      *> alphabet that defines an alphanumeric coded character set."
      *> Alphabet-name-1 references an alphabet of a national coded
      *> character set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5K001.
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
<<     FD  F CODE-SET FOR ALPHANUMERIC IS A-NAT.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
