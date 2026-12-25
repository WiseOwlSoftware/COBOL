      *>--- conformance-case
      *> id: apply-commit-unlock
      *> rules: [SR-14.9.47.3-2, SR-9.1.16-p6]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: unlock-apply-commit-refusal-control
      *> requires: [A.3-6, A.4.3, A.4.7]
      *> source-format: fixed
      *>---
      *> ISO 14.9.47.3 SR2: "File-name-1 shall not be a file specified
      *> in an APPLY COMMIT clause." The marked line breaks it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCUNLCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "APCUNLCKf.dat"
               ORGANIZATION IS RELATIVE.
           SELECT G ASSIGN TO "APCUNLCKg.dat"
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
<<         UNLOCK F RECORDS.
           CLOSE G.
           DISPLAY "OK".
           STOP RUN.
