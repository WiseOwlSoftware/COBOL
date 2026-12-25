      *>--- conformance-case
      *> id: code-set-alphanumeric-second-record-binary
      *> rules: [2002-SR-13.16.13.2-3, 2014-SR-13.18.13.2-3,
      *>    SR-13.18.13.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: code-set-alphanumeric-second-record-binary-control
      *> requires: [A.3-15, A.3-27]
      *> source-format: fixed
      *>---
      *> §2023:13.18.13.3 SR3a (§2014:13.18.13.2 SR3a, §2002:13.16.13.2
      *> SR3a): "if alphabet-name-1 is specified, all elementary data
      *> items of all record description entries associated with the
      *> file shall be described as usage display".
      *> The first record description entry has an item of usage
      *> display, the second one an item of usage binary.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSBIN2.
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
<<     01  R2 PIC 9(4) BINARY.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
