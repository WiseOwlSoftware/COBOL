      *>--- conformance-case
      *> id: read-random-access-at-end-control
      *> rules: [2002-SR-14.8.29.2-6, 2014-SR-14.9.29.2-5,
      *>    SR-14.9.30.3-6, 1985-SR-VIII.4.5.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> read-random-access-at-end:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDRAE-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdrae.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 K PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           READ F INVALID KEY CONTINUE END-READ.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
