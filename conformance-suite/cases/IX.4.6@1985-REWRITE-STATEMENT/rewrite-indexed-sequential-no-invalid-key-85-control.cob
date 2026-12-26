      *>--- conformance-case
      *> id: rewrite-indexed-sequential-no-invalid-key-85-control
      *> rules: [1985-SR-IX.4.6.3-3]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> The control of rewrite-indexed-sequential-no-invalid-key-85: the
      *> REWRITE statement has the INVALID KEY phrase. The record that is
      *> read back has the new value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RISC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RWISEQ.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K PIC X(4).
           05 V PIC X(3).
       WORKING-STORAGE SECTION.
       01  W PIC X(7).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "0001OLD" TO R.
           WRITE R INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE F.
           OPEN I-O F.
           READ F AT END DISPLAY "NO RECORD".
           MOVE "NEW" TO V.
           REWRITE R INVALID KEY DISPLAY "REWRITE FAILED".
           CLOSE F.
           OPEN INPUT F.
           READ F INTO W AT END DISPLAY "NO RECORD".
           CLOSE F.
           DISPLAY W.
           STOP RUN.
