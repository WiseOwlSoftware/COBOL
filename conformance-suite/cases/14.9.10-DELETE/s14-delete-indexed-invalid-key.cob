      *>--- conformance-case
      *> id: s14-delete-indexed-invalid-key
      *> rules: [2002-SR-14.8.9.2-2, 2014-SR-14.9.9.2-2,
      *>    SR-14.9.10.3-2, 1985-SR-IX.4.3.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: s14-delete-indexed-invalid-key-ok
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.3.3 syntax rule 1: neither INVALID KEY nor NOT
      *> INVALID KEY is specified for a DELETE of a file in sequential
      *> access mode. The marked line writes INVALID KEY for indexed
      *> organization.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DXI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s14dxi.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC.
          05 K PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "AAAA" TO REC
           WRITE REC INVALID KEY CONTINUE END-WRITE
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
<<         DELETE F RECORD INVALID KEY CONTINUE END-DELETE
           CLOSE F
           DISPLAY "DONE"
           STOP RUN.
