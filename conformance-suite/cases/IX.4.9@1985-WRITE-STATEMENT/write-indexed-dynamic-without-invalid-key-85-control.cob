      *>--- conformance-case
      *> id: write-indexed-dynamic-without-invalid-key-85-control
      *> rules: [1985-SR-IX.4.9.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of write-indexed-dynamic-without-invalid-key-85:
      *> the WRITE has the INVALID KEY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18WBC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M18WBC.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  K PIC X(4).
           05  D PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "0001" TO K.
           MOVE "REC1" TO D.
           WRITE R INVALID KEY DISPLAY "INVALID".
           CLOSE F.
           OPEN INPUT F.
           MOVE "0001" TO K.
           READ F INVALID KEY DISPLAY "NONE".
           DISPLAY D.
           CLOSE F.
           STOP RUN.
