      *>--- conformance-case
      *> id: pb692-access-random-line-sequential-control
      *> rules: [SR-12.4.5.5.2-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of pb692-access-random-line-sequential:
      *> the access mode is SEQUENTIAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB692N4K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb692n4K.dat"
               ORGANIZATION IS LINE SEQUENTIAL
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
