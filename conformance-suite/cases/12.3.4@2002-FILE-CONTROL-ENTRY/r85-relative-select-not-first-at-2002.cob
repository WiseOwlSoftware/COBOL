      *>--- conformance-case
      *> id: r85-relative-select-not-first-at-2002
      *> rules: [2002-SR-12.3.4.2-1, 2014-SR-12.4.4.2-1, SR-12.4.5.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: r85-relative-select-not-first-control-at-2002
      *> source-format: fixed
      *>---
      *> §1985:VIII.2.3.3 SR1: "The SELECT clause must be specified
      *> first in the file control entry." The ORGANIZATION clause
      *> stands before the SELECT clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85BMF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         ORGANIZATION IS RELATIVE SELECT F1
               ASSIGN TO "R85BMF1.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-K PIC X(2).
           05  F1-V PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
