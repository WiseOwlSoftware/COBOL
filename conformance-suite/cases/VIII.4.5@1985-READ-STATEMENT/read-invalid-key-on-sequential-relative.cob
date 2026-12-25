      *>--- conformance-case
      *> id: read-invalid-key-on-sequential-relative
      *> rules: [1985-SR-VIII.4.5.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: read-invalid-key-on-sequential-relative-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDSEQR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdseqr.dat"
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
<<         READ F INVALID KEY CONTINUE END-READ.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
