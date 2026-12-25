      *>--- conformance-case
      *> id: r85-alternate-key-outside-the-record
      *> rules: [1985-SR-IX.2.5.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-alternate-key-outside-the-record-control
      *> source-format: fixed
      *>---
      *> §1985:IX.2.5.3 SR2: "Data-name-1 must be defined as a data
      *> item of the category alphanumeric within a record description
      *> entry associated with the file-name to which the ALTERNATE
      *> RECORD KEY clause is subordinate." The alternate key W-K is an
      *> item of the Working-Storage Section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CQF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85CQF1.DAT"
               ORGANIZATION IS INDEXED
<<             RECORD KEY IS F1-K ALTERNATE RECORD KEY IS W-K.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-K PIC X(3).
           05  F1-A PIC X(4).
           05  F1-N PIC 9(4).
           05  F1-S REDEFINES F1-N PIC X(2).
           05  F1-P REDEFINES F1-N PIC X(4).
       WORKING-STORAGE SECTION.
       01  W-K PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
