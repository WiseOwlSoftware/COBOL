      *>--- conformance-case
      *> id: r85-alternate-key-outside-the-record-control
      *> rules: [1985-SR-IX.2.5.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.2.5.3 SR2: "Data-name-1 must be defined as a data
      *> item of the category alphanumeric within a record description
      *> entry associated with the file-name to which the ALTERNATE
      *> RECORD KEY clause is subordinate." The program without the
      *> violation; the control of
      *> r85-alternate-key-outside-the-record and
      *> r85-alternate-key-in-another-files-record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CQC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85CQC1.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F1-K ALTERNATE RECORD KEY IS F1-A.
           SELECT F2 ASSIGN TO "R85CQC2.DAT".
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
