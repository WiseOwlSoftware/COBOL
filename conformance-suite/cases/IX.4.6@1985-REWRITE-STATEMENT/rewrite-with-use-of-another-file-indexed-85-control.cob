      *>--- conformance-case
      *> id: rewrite-with-use-of-another-file-indexed-85-control
      *> rules: [1985-SR-IX.4.6.3-3]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> Control of
      *> rewrite-with-use-of-another-file-indexed-85.
      *> The INVALID KEY phrase is specified. The file is empty, so it is
      *> executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWUOFIC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwuofic.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS K.
           SELECT G ASSIGN TO "RWUOFICG.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  G.
       01  G-REC PIC X(4).
       FD  F.
       01  R.
           05 K PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
       D1-P.
           DISPLAY "USE PROCEDURE".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN I-O F.
           MOVE "0001" TO K.
           REWRITE R INVALID KEY DISPLAY "NONE" END-REWRITE.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
