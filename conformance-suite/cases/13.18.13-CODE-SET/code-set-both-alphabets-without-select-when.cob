      *>--- conformance-case
      *> id: code-set-both-alphabets-without-select-when
      *> rules: [SR-13.18.13.3-3, 2014-SR-13.18.13.2-3,
      *>    2002-SR-13.16.13.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: code_set_one_alphabet_without_select_when
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §2023:13.18.13.3 SR3: "If there are record description entries
      *> associated with the file and no SELECT WHEN clauses are
      *> specified, either alphabet-name-1 or alphabet-name-2 may be
      *> specified, but not both; and: a) if alphabet-name-1 is
      *> specified, all elementary data items of all record description
      *> entries associated with the file shall be described as usage
      *> display, and any signed numeric data items shall be described
      *> with the SIGN IS SEPARATE clause. b) if alphabet-name-2 is
      *> specified, all elementary data items of all record description
      *> entries associated with the file shall be described as usage
      *> national, and any signed numeric data items shall be described
      *> with the SIGN IS SEPARATE clause."
      *> Both alphabet-names are specified although the record has no
      *> SELECT WHEN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5K003.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-ONE IS STANDARD-1
           ALPHABET A-NAT FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c5k003.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
<<     FD  F CODE-SET IS A-ONE A-NAT.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
