      *>--- conformance-case
      *> id: start-with-use-of-another-file-relative-85-control
      *> rules: [1985-SR-VIII.4.7.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> Control of
      *> start-with-use-of-another-file-relative-85.
      *> The USE procedure is for the file of the START. The file is
      *> empty, so the invalid key condition exists and the procedure is
      *> executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STUOFRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "STUOFRC.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT G ASSIGN TO "STUOFRCG.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  G.
       01  G-REC PIC X(4).
       FD  F1.
       01  RL-REC PIC X(8).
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
           MOVE 1 TO RK
           START F1 KEY IS = RK
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
