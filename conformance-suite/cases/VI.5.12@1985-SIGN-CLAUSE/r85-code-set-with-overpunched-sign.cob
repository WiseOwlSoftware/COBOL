      *>--- conformance-case
      *> id: r85-code-set-with-overpunched-sign
      *> rules: [1985-SR-VI.5.12.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.12.3 SR3: "If the CODE-SET clause is specified in a
      *> file description entry, any signed numeric data description
      *> entries associated with that file description entry must be
      *> described with the SIGN IS SEPARATE clause."
      *> N is signed and has no SIGN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C20.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "own85c20.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F
           CODE-SET IS AL1.
       01  R.
           05  N PIC S9(4).
       PROCEDURE DIVISION.
       M.
           STOP RUN.
