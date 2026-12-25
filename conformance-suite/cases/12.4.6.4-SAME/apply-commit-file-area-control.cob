      *>--- conformance-case
      *> id: apply-commit-file-area-control
      *> rules: [SR-12.4.6.4.3-11]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> The control of apply-commit-file-area: neither file of the
      *> SAME clause is subject to APPLY COMMIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16ACC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A16ACC1.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT G ASSIGN TO "A16ACC2.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT H ASSIGN TO "A16ACC3.DAT"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           SAME AREA FOR F H.
           APPLY COMMIT ON G.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       FD  G.
       01  G-REC PIC X(10).
       FD  H.
       01  H-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
