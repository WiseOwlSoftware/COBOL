      *>--- conformance-case
      *> id: code-set-national-second-record-display-control
      *> rules: [2002-SR-13.16.13.2-3, 2014-SR-13.18.13.2-3,
      *>    SR-13.18.13.3-3]
      *> accept: {from: 2002}
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> The control of code-set-national-second-record-display: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSNAT2C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS STANDARD-1
           ALPHABET NN FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "csnat2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET FOR NATIONAL IS NN.
       01  R1 PIC N(2).
       01  R2 PIC N(1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
