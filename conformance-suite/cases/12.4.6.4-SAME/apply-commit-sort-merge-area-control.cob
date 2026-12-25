      *>--- conformance-case
      *> id: apply-commit-sort-merge-area-control
      *> rules: [SR-12.4.6.4.3-11]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> The control of apply-commit-sort-merge-area:
      *> the same program without the APPLY COMMIT clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420ACSK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420acsf.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT S ASSIGN TO "m420acss.dat".
       I-O-CONTROL.
           SAME SORT AREA FOR S F.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(6).
       SD  S.
       01  S-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
