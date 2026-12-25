      *>--- conformance-case
      *> id: read-not-invalid-key-on-sequential-indexed-control
      *> rules: [1985-SR-IX.4.5.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.3 SR4: "Format 1 must be used for all files in
      *> sequential access mode." F is in sequential access mode.
      *> The control of read-not-invalid-key-on-sequential-indexed:
      *> the READ statement has the NOT AT END phrase of format 1, and
      *> the USE procedure stands for the AT END phrase. The file has
      *> one record, so the phrase is executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M17RNIC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m17rnic.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       F-ERR-P.
           DISPLAY "USE PROCEDURE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "0001" TO R.
           WRITE R INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F.
           OPEN INPUT F.
           READ F NOT AT END DISPLAY "READ " R END-READ.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
