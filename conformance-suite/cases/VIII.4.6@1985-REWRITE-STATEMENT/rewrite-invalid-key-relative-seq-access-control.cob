      *>--- conformance-case
      *> id: rewrite-invalid-key-relative-seq-access-control
      *> rules: [2002-SR-14.8.33.2-3, 2014-SR-14.9.33.2-2,
      *>    SR-14.9.35.3-2, 1985-SR-VIII.4.6.3-3, 1985-SR-VIII.4.6.3-4]
      *> accept: {from: 85}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> The control of
      *> rewrite-invalid-key-relative-seq-access:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWIKR-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwikr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "AAAA" TO R.
           WRITE R INVALID KEY CONTINUE END-WRITE.
           CLOSE F.
           OPEN I-O F.
           READ F AT END CONTINUE END-READ.
           REWRITE R END-REWRITE.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
