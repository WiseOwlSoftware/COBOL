      *>--- conformance-case
      *> id: rewrite-from-integer-function-relative-control
      *> rules: [1985-SR-VIII.4.6.3-1]
      *> accept: [85]
      *> source-format: fixed
      *> requires: [A.3-32, A.3-35, intrinsic-function-module]
      *>---
      *> The control of
      *> rewrite-from-integer-function-relative:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFNR-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwfnr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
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
           REWRITE R FROM FUNCTION UPPER-CASE(X).
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
