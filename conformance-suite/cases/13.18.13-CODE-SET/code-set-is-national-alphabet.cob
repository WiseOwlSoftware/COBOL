      *>--- conformance-case
      *> id: code-set-is-national-alphabet
      *> rules: [SR-13.18.13.3-1, 2014-SR-13.18.13.2-1,
      *>    2002-SR-13.16.13.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: code-set-is-national-alphabet-control
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §2023:13.18.13.3 SR1: "Alphabet-name-1 shall reference an
      *> alphabet that defines an alphanumeric coded character set."
      *> §2002:13.16.13.2 SR1 and §2014:13.18.13.2 SR1 say the same.
      *> The clause has the form without FOR, whose first name is
      *> alphabet-name-1, and the name is of a national alphabet. A
      *> compiler that asks for the class of the alphabet in the phrase
      *> FOR ALPHANUMERIC only takes the clause for a national code
      *> set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSPLN1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-ONE IS STANDARD-1
           ALPHABET A-NAT FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "cspln1.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
<<     FD  F CODE-SET IS A-NAT.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
