      *>--- conformance-case
      *> id: use-later-file-names-in-two-statements-85-control
      *> rules: [1985-SR-VII.4.6.3-3, 1985-SR-VIII.4.8.3-3,
      *>    1985-SR-IX.4.8.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> use-later-file-names-in-two-statements-85: the second USE
      *> statement names no file of the first one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M6UTWC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M6UTWC1.dat".
           SELECT F2 ASSIGN TO "M6UTWC2.dat".
           SELECT S ASSIGN TO "M6UTWC3.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT R ASSIGN TO "M6UTWC4.dat"
               ORGANIZATION IS RELATIVE.
           SELECT X ASSIGN TO "M6UTWC5.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS X-K.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-R PIC X(4).
       FD  F2.
       01  F2-R PIC X(4).
       FD  S.
       01  S-R PIC X(4).
       FD  R.
       01  R-R PIC X(4).
       FD  X.
       01  X-R.
           05  X-K PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1 S R X.
       D1-P.
           CONTINUE.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       D2-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
