      *>--- conformance-case
      *> id: write-relative-random-without-invalid-key-85-control
      *> rules: [1985-SR-VIII.4.9.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of write-relative-random-without-invalid-key-85:
      *> the WRITE has the INVALID KEY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18WAC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M18WAC.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  D PIC X(4).
       WORKING-STORAGE SECTION.
       01  K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE 1 TO K.
           MOVE "REC1" TO D.
           WRITE R INVALID KEY DISPLAY "INVALID".
           CLOSE F.
           OPEN INPUT F.
           MOVE 1 TO K.
           READ F INVALID KEY DISPLAY "NONE".
           DISPLAY D.
           CLOSE F.
           STOP RUN.
