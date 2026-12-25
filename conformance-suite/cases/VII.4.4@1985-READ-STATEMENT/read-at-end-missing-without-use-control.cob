      *>--- conformance-case
      *> id: read-at-end-missing-without-use-control
      *> rules: [1985-SR-VII.4.4.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> read-at-end-missing-without-use:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDNOAE-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdnoae.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "END" END-READ.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
