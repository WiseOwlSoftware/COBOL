*>--- conformance-case
*> id: apply-commit-unlock-control
*> rules: [SR-14.9.47.3-2, SR-9.1.16-p6]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of apply-commit-unlock:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCUNLCKK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "apcunlckK.dat"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT F.
           CONTINUE.
           CLOSE F.
           STOP RUN.
