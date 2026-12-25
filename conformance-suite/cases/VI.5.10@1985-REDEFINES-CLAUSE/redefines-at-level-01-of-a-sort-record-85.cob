      *>--- conformance-case
      *> id: redefines-at-level-01-of-a-sort-record-85
      *> rules: [1985-SR-VI.5.10.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: redefines-at-level-01-of-a-sort-record-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.10.3 SR3: "This clause must not be used in level 01
      *> entries in the File Section." The marked entry is the second
      *> record of a sort-merge file description entry.
      *> Fails if the compiler makes the check for the records of an FD
      *> entry only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006RS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "m1006s.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  R1 PIC X(10).
<<     01  R2 REDEFINES R1 PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
