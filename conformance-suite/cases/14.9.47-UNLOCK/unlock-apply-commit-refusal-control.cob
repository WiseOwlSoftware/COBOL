      *>--- conformance-case
      *> id: unlock-apply-commit-refusal-control
      *> rules: [SR-14.9.47.3-2, SR-9.1.16-p6]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3, A.4.7]
      *> source-format: fixed
      *>---
      *> The legal twin of UNLOCK on a file of an APPLY COMMIT clause
      *> (ISO 14.9.47.3 SR2): the same program unlocks a file that no
      *> APPLY COMMIT clause names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4ULAOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "C4ULAOKf.dat"
               ORGANIZATION IS RELATIVE.
           SELECT G ASSIGN TO "C4ULAOKg.dat"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       FD G.
       01 G-REC PIC X(10).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT G.
           UNLOCK G RECORDS.
           CLOSE G.
           DISPLAY "OK".
           STOP RUN.
