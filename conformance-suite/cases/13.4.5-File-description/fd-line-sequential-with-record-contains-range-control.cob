      *>--- conformance-case
      *> id: fd-line-sequential-with-record-contains-range-control
      *> rules: [SR-13.4.5.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of fd-line-sequential-with-record-contains-range:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420LSRK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420lsr.txt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-ONE PIC X.
       01  F-TEN PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
