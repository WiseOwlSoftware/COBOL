      *>--- conformance-case
      *> id: read-not-invalid-key-on-sequential-relative-control
      *> rules: [1985-SR-VIII.4.5.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.5.3 SR2: "Format 1 must be used for all files in
      *> sequential access mode." F is in sequential access mode.
      *> The control of read-not-invalid-key-on-sequential-relative:
      *> the READ statement has the NOT AT END phrase of format 1, and
      *> the USE procedure stands for the AT END phrase. The file has
      *> one record, so the phrase is executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M17RNRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m17rnrc.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 1.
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
