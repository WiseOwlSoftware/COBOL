      *>--- conformance-case
      *> id: read-invalid-key-on-sequential-relative-control
      *> rules: [1985-SR-VIII.4.5.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> read-invalid-key-on-sequential-relative:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDSEQR-C.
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
           READ F AT END CONTINUE END-READ.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
