      *>--- conformance-case
      *> id: fd-line-sequential-with-block-contains
      *> rules: [SR-13.4.5.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: fd-line-sequential-with-block-contains-ok
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR4: with the LINE SEQUENTIAL phrase neither the
      *> BLOCK CONTAINS clause nor the RECORD clause shall be specified.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDLSBC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fdlsbc.txt"
               ORGANIZATION LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
<<     FD  F BLOCK CONTAINS 1 RECORDS.
       01  R PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
