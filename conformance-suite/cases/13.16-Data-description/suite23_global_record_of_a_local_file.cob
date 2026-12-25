      *>--- conformance-case
      *> id: suite23_global_record_of_a_local_file
      *> rules: [GR-13.16.1-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.16.1: a level 1 entry of the file section
      *> determines whether the record and its subordinate items
      *> have global names. The file description entry of F has no
      *> GLOBAL clause and the record R1 has one, so the contained
      *> program reads R1A by its name. A compiler that takes the
      *> attribute from the file description entry only refuses R1A
      *> in the contained program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23GRL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s23grl.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R1 GLOBAL.
           05  R1A PIC X(2).
           05  R1B PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ABCD" TO R1
           WRITE R1
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "NO RECORD" END-READ
           CALL "S23GRI"
           CLOSE F
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23GRI.
       PROCEDURE DIVISION.
       IN-P.
           DISPLAY R1A " " R1B
           EXIT PROGRAM.
       END PROGRAM S23GRI.
       END PROGRAM S23GRL.
