*>--- conformance-case
*> id: apply-commit-lock-mode-sequential
*> rules: [SR-12.4.5.9.3-1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: apply-commit-lock-mode-control
*> requires: [A.3-6, A.4.3, A.4.7]
*> source-format: free
*>---
*> §2023:12.4.5.9.3 SR1: "This clause shall not be specified for a file that is the subject of an APPLY COMMIT clause for
*> which there is an implicit LOCK MODE IS AUTOMATIC WITH LOCK ON MULTIPLE RECORDS applied automatically, including for
*> sequential files."
*> The file is a sequential one; that of apply-commit-lock-mode is relative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCLOCKS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "apclocks.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC.
       I-O-CONTROL.
           APPLY COMMIT ON F. *> <<
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
