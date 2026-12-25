      *>--- conformance-case
      *> id: pb692-access-dynamic-organization-omitted-control
      *> rules: [SR-12.4.5.5.2-2, 2014-SR-12.4.4.4.2-2,
      *>    2002-SR-12.3.4.4.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb692-access-dynamic-organization-omitted:
      *> the access mode is SEQUENTIAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB692N3K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb692n3K.dat"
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
