      *>--- conformance-case
      *> id: pb692-access-dynamic-organization-sequential-control
      *> rules: [SR-12.4.5.5.2-2, 2014-SR-12.4.4.4.2-2,
      *>    2014-GR-9.1.8-p2, 2002-SR-12.3.4.4.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb692-access-dynamic-organization-sequential:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB692N2K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb692n2K.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           CLOSE F.
           STOP RUN.
