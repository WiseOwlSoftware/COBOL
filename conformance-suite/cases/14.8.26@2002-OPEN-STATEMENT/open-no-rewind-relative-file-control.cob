      *>--- conformance-case
      *> id: open-no-rewind-relative-file-control
      *> rules: [2002-SR-14.8.26.2-4, 2014-SR-14.9.26.2-4,
      *>    SR-14.9.27.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> open-no-rewind-relative-file:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNRW-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "opnrw.dat"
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
           DISPLAY "DONE".
           STOP RUN.
