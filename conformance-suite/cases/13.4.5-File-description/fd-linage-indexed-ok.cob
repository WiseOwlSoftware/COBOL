      *>--- conformance-case
      *> id: fd-linage-indexed-ok
      *> rules: [2002-SR-13.3.4.2-6, 2014-SR-13.4.4.2-6, SR-13.4.5.3-7,
      *>    1985-SR-X.4.2.3-1, 1985-SR-X.4.2.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of fd-linage-indexed: the same program without the
      *> LINAGE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7AFLX1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "r7aflx1.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  K PIC X(4).
           05  D PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
