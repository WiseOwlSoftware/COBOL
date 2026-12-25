      *>--- conformance-case
      *> id: rewrite-from-own-record-indexed
      *> rules: [1985-SR-IX.4.6.3-1]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: rewrite-from-own-record-indexed-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWSAMI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwsami.dat"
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
           OPEN I-O F.
<<         REWRITE R FROM R INVALID KEY CONTINUE END-REWRITE.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
