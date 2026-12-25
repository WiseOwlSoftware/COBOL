      *>--- conformance-case
      *> id: read-random-apply-commit-with-lock-control
      *> rules: [SR-14.9.30.3-5]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> The control of read-random-apply-commit-with-lock: the READ
      *> statement has none of the phrases.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3RAC-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3RAC.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "AAAA" TO FR.
           WRITE FR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F.
           OPEN INPUT F.
           READ F INVALID KEY DISPLAY "NONE" END-READ.
           DISPLAY "READ " FR.
           CLOSE F.
           STOP RUN.
