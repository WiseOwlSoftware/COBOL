      *>--- conformance-case
      *> id: r85-indexed-file-without-description-control
      *> rules: [1985-SR-IX.2.3.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.2.3.3 SR2: "Each file-name specified in the SELECT
      *> clause must have a file description entry in the Data Division
      *> of the same program." The program without the violation; the
      *> control of r85-indexed-file-without-description.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85C2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85C2C1.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F1-K.
           SELECT F2 ASSIGN TO "R85C2C2.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F2-K.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-K PIC X(2).
           05  F1-V PIC X(3).
       FD  F2.
       01  F2-REC.
           05  F2-K PIC X(2).
           05  F2-V PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
