      *>--- conformance-case
      *> id: fd-rewrite-file-without-from-ok
      *> rules: [2002-SR-13.3.4.2-3, 2014-SR-13.4.4.2-3, SR-13.4.5.3-3]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> The control of fd-rewrite-file-without-from:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDRWNOFR-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "FDRWNOFR-C.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 10 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  W PIC X(10) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           WRITE FILE F FROM W
           CLOSE F
           OPEN I-O F
           READ F INTO W
           REWRITE FILE F FROM W
           CLOSE F
           DISPLAY "OK"
           STOP RUN.
