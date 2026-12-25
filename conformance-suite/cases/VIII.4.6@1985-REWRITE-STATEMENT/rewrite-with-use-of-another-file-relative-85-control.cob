      *>--- conformance-case
      *> id: rewrite-with-use-of-another-file-relative-85-control
      *> rules: [1985-SR-VIII.4.6.3-4]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> Control of
      *> rewrite-with-use-of-another-file-relative-85.
      *> The INVALID KEY phrase is specified. The file is empty, so it is
      *> executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWUOFRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwuofrc.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
           SELECT G ASSIGN TO "RWUOFRCG.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  G.
       01  G-REC PIC X(4).
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 1.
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
           MOVE 1 TO RK.
           MOVE "ABCD" TO R.
           REWRITE R INVALID KEY DISPLAY "NONE" END-REWRITE.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
