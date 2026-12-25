      *>--- conformance-case
      *> id: read-invalid-key-on-sequential-indexed
      *> rules: [1985-SR-IX.4.5.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: read-invalid-key-on-sequential-indexed-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDSEQI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdseqi.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
<<         READ F INVALID KEY CONTINUE END-READ.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
