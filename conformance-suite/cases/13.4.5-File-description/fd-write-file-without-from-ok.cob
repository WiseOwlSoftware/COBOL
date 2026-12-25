      *>--- conformance-case
      *> id: fd-write-file-without-from-ok
      *> rules: [2002-SR-13.3.4.2-3, 2014-SR-13.4.4.2-3, SR-13.4.5.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.13]
      *> source-format: fixed
      *>---
      *> The control of fd-write-file-without-from:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDWRNOFR-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "FDWRNOFR-C.dat" ORGANIZATION SEQUENTIAL.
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
           DISPLAY "OK"
           STOP RUN.
