      *>--- conformance-case
      *> id: rewrite-from-integer-function-sequential
      *> rules: [1985-SR-VII.4.5.3-1]
      *> requires: [A.3-32, A.3-35, intrinsic-function-module]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: rewrite-from-integer-function-sequential-control
      *>---
      *> The leg of §1985:VII.4.5.3 SR1: identifier-1 is a
      *> function-identifier of an integer function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFNS.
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
<<         REWRITE R FROM FUNCTION LENGTH(X).
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
