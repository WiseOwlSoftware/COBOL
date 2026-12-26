      *>--- conformance-case
      *> id: relative-file-without-record-clause
      *> rules: [2002-SR-13.3.4.2-3, 2014-SR-13.4.4.2-3,
      *>    SR-13.4.5.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: relative-file-without-record-clause-control
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR3 (§2014:13.4.4.2 SR3, §2002:13.3.4.2 SR3),
      *> under the heading FORMATS 1 AND 2: "When no record description
      *> entries are specified: a) a RECORD clause shall be specified
      *> in the file description entry".
      *> F1 is a relative file (format 2) with neither. Fails if a
      *> compiler asks for the RECORD clause only when the file is
      *> sequential.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310RF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "m1310rf.dat"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
