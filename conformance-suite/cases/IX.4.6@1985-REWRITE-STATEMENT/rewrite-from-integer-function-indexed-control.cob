      *>--- conformance-case
      *> id: rewrite-from-integer-function-indexed-control
      *> rules: [1985-SR-IX.4.6.3-1]
      *> accept: [85]
      *> source-format: fixed
      *> requires: [A.3-32, A.3-35, intrinsic-function-module]
      *>---
      *> The control of
      *> rewrite-from-integer-function-indexed:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFNI-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwfni.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K PIC X(4).
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "aaaa".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "AAAA" TO R.
           WRITE R
               INVALID KEY DISPLAY "BAD" END-WRITE.
           CLOSE F.
           OPEN I-O F.
           READ F AT END DISPLAY "NONE" END-READ.
           REWRITE R FROM FUNCTION UPPER-CASE(X)
               INVALID KEY DISPLAY "BAD KEY" END-REWRITE.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
