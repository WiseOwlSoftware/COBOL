      *>--- conformance-case
      *> id: fd-write-file-without-from
      *> rules: [2002-SR-13.3.4.2-3, 2014-SR-13.4.4.2-3, SR-13.4.5.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: fd-write-file-without-from-ok
      *> requires: [A.4.13]
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR3 b): for a file with no record description entry a
      *> WRITE statement specifies the FILE phrase and the FROM phrase. The
      *> statement's own rule says the same, in every program.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDWRNOFR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fdwrnofr.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 10 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  W PIC X(10) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
<<         WRITE FILE F
           CLOSE F
           DISPLAY "OK"
           STOP RUN.
