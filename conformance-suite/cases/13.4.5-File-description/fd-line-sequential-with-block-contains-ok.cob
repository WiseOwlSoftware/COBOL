      *>--- conformance-case
      *> id: fd-line-sequential-with-block-contains-ok
      *> rules: [SR-13.4.5.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of fd-line-sequential-with-block-contains:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDLSBC-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "FDLSBC-C.txt"
               ORGANIZATION LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
