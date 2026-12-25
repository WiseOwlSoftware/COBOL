      *>--- conformance-case
      *> id: e85-idx-open-after-close-with-lock
      *> rules: [1985-GR-IX.4.4.4-5, 1985-GR-IX.4.8.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.4.4 GR5: each later OPEN of a file "must be
      *> preceded by the execution of a CLOSE statement, without the
      *> LOCK phrase, for that file"; the I-O status of an OPEN after a
      *> CLOSE WITH LOCK is 38 (§1985:IX.1.3.4). §1985:IX.4.8.4 GR5b:
      *> the procedure of USE ON INPUT is executed for any file "in the
      *> process of being opened in the input mode". The USE procedure
      *> for OUTPUT would display another line. The procedure ends the
      *> run, so what the implementor does after a critical status
      *> decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A24.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "E85A24.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS XK
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  X.
       01  X-R.
           05 XK PIC X(2).
           05 XV PIC X(2).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       D1-P.
           DISPLAY "USE OUTPUT " ST.
           STOP RUN.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D2-P.
           DISPLAY "USE INPUT " ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT X.
           MOVE "K1V1" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "W INVALID".
           CLOSE X WITH LOCK.
           DISPLAY "CLOSE " ST.
           OPEN INPUT X.
           DISPLAY "OPENED AGAIN".
           STOP RUN.
