      *>--- conformance-case
      *> id: fd-rewrite-file-without-from
      *> rules: [2002-SR-13.3.4.2-3, 2014-SR-13.4.4.2-3, SR-13.4.5.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: fd-rewrite-file-without-from-ok
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR3 b): for a file with no record description entry a
      *> REWRITE statement specifies the FILE phrase and the FROM phrase. The
      *> statement's own rule says the same, in every program.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDRWNOFR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fdrwnofr.dat" ORGANIZATION SEQUENTIAL.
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
<<         REWRITE FILE F
           CLOSE F
           DISPLAY "OK"
           STOP RUN.
