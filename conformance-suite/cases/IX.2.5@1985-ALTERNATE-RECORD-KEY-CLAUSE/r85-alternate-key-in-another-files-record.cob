      *>--- conformance-case
      *> id: r85-alternate-key-in-another-files-record
      *> rules: [1985-SR-IX.2.5.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-alternate-key-outside-the-record-control
      *> source-format: fixed
      *>---
      *> §1985:IX.2.5.3 SR2: "Data-name-1 must be defined as a data item
      *> of the category alphanumeric within a record description entry
      *> associated with the file-name to which the ALTERNATE RECORD KEY
      *> clause is subordinate." The key F2-A is alphanumeric and stands
      *> in the record of another file, F2. A compiler that takes any
      *> item of the File Section accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CQX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85CQX1.DAT"
               ORGANIZATION IS INDEXED
<<             RECORD KEY IS F1-K ALTERNATE RECORD KEY IS F2-A.
           SELECT F2 ASSIGN TO "R85CQX2.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-K PIC X(3).
           05  F1-A PIC X(4).
           05  F1-N PIC 9(4).
           05  F1-S REDEFINES F1-N PIC X(2).
           05  F1-P REDEFINES F1-N PIC X(4).
       FD  F2.
       01  F2-REC.
           05  F2-K PIC X(3).
           05  F2-A PIC X(4).
       WORKING-STORAGE SECTION.
       01  W-K PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
