      *>--- conformance-case
      *> id: rewrite-from-integer-function-relative
      *> rules: [1985-SR-VIII.4.6.3-1]
      *> requires: [A.3-32, A.3-35, intrinsic-function-module]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: rewrite-from-integer-function-relative-control
      *>---
      *> The leg of §1985:VIII.4.6.3 SR1: identifier-1 is a
      *> function-identifier of an integer function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFNR.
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
<<         REWRITE R FROM FUNCTION LENGTH(X).
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
