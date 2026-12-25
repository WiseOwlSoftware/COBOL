      *>--- conformance-case
      *> id: rewrite-invalid-key-missing-indexed-control
      *> rules: [1985-SR-IX.4.6.3-3]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> The control of
      *> rewrite-invalid-key-missing-indexed:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWNOII-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwnoii.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN I-O F.
           MOVE "0001" TO K.
           REWRITE R INVALID KEY DISPLAY "NONE" END-REWRITE.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
