      *>--- conformance-case
      *> id: code-set-is-national-alphabet-control
      *> rules: [SR-13.18.13.3-1, 2014-SR-13.18.13.2-1,
      *>    2002-SR-13.16.13.2-1]
      *> accept: {from: 2002}
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> The control of code-set-is-national-alphabet: the same program
      *> without the violation, accepted.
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
       FD  F CODE-SET IS A-ONE.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
