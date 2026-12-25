      *>--- conformance-case
      *> id: r85-indexed-select-not-first
      *> rules: [1985-SR-IX.2.3.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-indexed-select-not-first-control
      *> source-format: fixed
      *>---
      *> §1985:IX.2.3.3 SR1: "The SELECT clause must be specified first
      *> in the file control entry." The ORGANIZATION clause stands
      *> before the SELECT clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CMF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         ORGANIZATION IS INDEXED SELECT F1
               ASSIGN TO "R85CMF1.DAT"
               RECORD KEY IS F1-K.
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
