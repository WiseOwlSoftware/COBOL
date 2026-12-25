      *>--- conformance-case
      *> id: code_set_alphanumeric_over_display_items
      *> rules: [SR-13.18.13.3-3, 2014-SR-13.18.13.2-3,
      *>    2002-SR-13.16.13.2-3, 2002-SR-13.16.50.2-3,
      *>    2014-SR-13.18.52.2-3, SR-13.18.52.3-3]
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
      *> The control of code-set-alphanumeric-over-a-binary-item: the
      *> same program with the violation removed (every elementary item
      *> is usage display).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C174.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-ONE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c5k004.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS A-ONE.
       01  R.
           05  A PIC X.
           05  B PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
