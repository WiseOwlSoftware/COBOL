      *>--- conformance-case
      *> id: code-set-alphanumeric-second-record-binary-control
      *> rules: [2002-SR-13.16.13.2-3, 2014-SR-13.18.13.2-3,
      *>    SR-13.18.13.3-3]
      *> accept: {from: 2002}
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> The control of code-set-alphanumeric-second-record-binary: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSBIN2C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS STANDARD-1
           ALPHABET NN FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "csbin2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET FOR ALPHANUMERIC IS AA.
       01  R1 PIC X(4).
       01  R2 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
