      *>--- conformance-case
      *> id: s14-delete-relative-not-invalid-key
      *> rules: [2002-SR-14.8.9.2-2, 2014-SR-14.9.9.2-2,
      *>    SR-14.9.10.3-2, 1985-SR-VIII.4.3.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: s14-delete-relative-not-invalid-key-ok
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.3.3 syntax rule 1: neither INVALID KEY nor NOT
      *> INVALID KEY is specified for a DELETE of a file in sequential
      *> access mode. The marked line writes NOT INVALID KEY for
      *> relative organization.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DRN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s14drn.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS R-K.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC.
          05 K PIC X(4).
       WORKING-STORAGE SECTION.
       01 R-K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "AAAA" TO REC
           WRITE REC INVALID KEY CONTINUE END-WRITE
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
<<         DELETE F RECORD NOT INVALID KEY CONTINUE END-DELETE
           CLOSE F
           DISPLAY "DONE"
           STOP RUN.
