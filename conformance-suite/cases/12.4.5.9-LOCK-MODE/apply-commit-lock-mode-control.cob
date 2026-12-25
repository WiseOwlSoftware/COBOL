*>--- conformance-case
*> id: apply-commit-lock-mode-control
*> rules: [SR-12.4.5.9.3-1, SR-9.1.16-p6]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of apply-commit-lock-mode:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCLOCKMK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "apclockmK.dat"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "CONTROL".
           STOP RUN.
