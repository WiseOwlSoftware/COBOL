      *>--- conformance-case
      *> id: start-with-use-of-another-file-indexed-85-control
      *> rules: [1985-SR-IX.4.7.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> Control of
      *> start-with-use-of-another-file-indexed-85.
      *> The USE procedure is for the file of the START. The file is
      *> empty, so the invalid key condition exists and the procedure is
      *> executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STUOFIC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "STUOFIC.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
           SELECT G ASSIGN TO "STUOFICG.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  G.
       01  G-REC PIC X(4).
       FD  F1.
       01  IX-REC.
           05 IX-KEY PIC X(4).
           05 IX-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D1-P.
           DISPLAY "USE PROCEDURE".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
           MOVE "AAAA" TO IX-KEY
           START F1 KEY IS = IX-KEY
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
