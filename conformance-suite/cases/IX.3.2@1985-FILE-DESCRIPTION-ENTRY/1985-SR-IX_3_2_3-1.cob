      *>--- conformance-case
      *> id: 1985-SR-IX_3_2_3-1
      *> rules: [1985-SR-IX.3.2.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-IX_3_2_3-1-control
      *> source-format: fixed
      *>---
      *> §1985:IX.3.2.3 SR1: "The level indicator FD identifies the
      *> beginning of a file description entry and must precede
      *> file-name-1." The entry of F1 has no level indicator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CEF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85CEF1.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F1-K.
       DATA DIVISION.
       FILE SECTION.
<<     F1.
       01  F1-REC.
           05  F1-K PIC X(2).
           05  F1-V PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
