      *>--- conformance-case
      *> id: pb1154-delete-file-multi-in-f3-ok
      *> rules: [SR-14.9.10.3-4]
      *> accept: {from: 2023}
      *> requires: [A.3-31]
      *> source-format: fixed
      *>---
      *> The control of pb1154-delete-file-multi-in-f3:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154H-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb1154h1.dat"
               ORGANIZATION LINE SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb1154h2.dat"
               ORGANIZATION LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               DELETE FILE F1
           WHEN EC-I-O
               DISPLAY "A"
           END-PERFORM.
           DISPLAY "DONE"
           STOP RUN.
