      *>--- conformance-case
      *> id: open-reversed-relative-file-control
      *> rules: [1985-SR-VII.4.3.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> open-reversed-relative-file:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPREV-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "oprev.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
