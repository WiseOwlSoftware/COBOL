      *>--- conformance-case
      *> id: open-no-rewind-relative-file
      *> rules: [2002-SR-14.8.26.2-4, 2014-SR-14.9.26.2-4,
      *>    SR-14.9.27.3-5]
      *> requires: [A.3-33]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: open-no-rewind-relative-file-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNRW.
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
<<         OPEN OUTPUT F WITH NO REWIND.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
