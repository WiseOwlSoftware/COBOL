      *>--- conformance-case
      *> id: rewrite-from-integer-function-sequential-control
      *> rules: [1985-SR-VII.4.5.3-1]
      *> accept: [85]
      *> source-format: fixed
      *> requires: [A.3-32, A.3-35, intrinsic-function-module]
      *>---
      *> The control of
      *> rewrite-from-integer-function-sequential:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFNS-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwfns.dat".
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
           WRITE R.
           CLOSE F.
           OPEN I-O F.
           READ F AT END DISPLAY "NONE" END-READ.
           REWRITE R FROM FUNCTION UPPER-CASE(X).
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
