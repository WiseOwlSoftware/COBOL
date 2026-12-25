      *>--- conformance-case
      *> id: code-set-national-second-record-display
      *> rules: [2002-SR-13.16.13.2-3, 2014-SR-13.18.13.2-3,
      *>    SR-13.18.13.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: code-set-national-second-record-display-control
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §2023:13.18.13.3 SR3b (§2014:13.18.13.2 SR3b, §2002:13.16.13.2
      *> SR3b): "if alphabet-name-2 is specified, all elementary data
      *> items of all record description entries associated with the
      *> file shall be described as usage national".
      *> The first record description entry has an item of usage
      *> national, the second one an item of usage display.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSNAT2.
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
<<     01  R2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
