      *>--- conformance-case
      *> id: code_set_alphanumeric_signed_separate
      *> rules: [SR-13.18.13.3-3, 2014-SR-13.18.13.2-3,
      *>    2002-SR-13.16.13.2-3, 1985-SR-VII.3.4.3-1]
      *> accept: {from: 85}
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
      *> The control of code-set-alphanumeric-signed-not-separate: the
      *> same program with the violation removed (the signed item has
      *> SIGN IS SEPARATE).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C104.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-ONE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c5k005.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS A-ONE.
       01  R.
           05  N PIC S9(4) SIGN IS TRAILING SEPARATE.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
