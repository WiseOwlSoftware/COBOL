      *>--- conformance-case
      *> id: code-set-second-record-binary-85
      *> rules: [1985-SR-VII.3.4.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: code-set-second-record-binary-85-control
      *> requires: [A.3-15, A.3-27]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.4.3 SR1: "If the CODE-SET clause is specified
      *> for a file, all data in that file must be described as USAGE
      *> IS DISPLAY". The first record description entry complies,
      *> the item of the second one is binary. Fails if a compiler
      *> checks only the first record description entry of the file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607CSF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M607CSF.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS AA.
       01  R1 PIC X(4).
<<     01  R2 PIC 9(4) BINARY.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
