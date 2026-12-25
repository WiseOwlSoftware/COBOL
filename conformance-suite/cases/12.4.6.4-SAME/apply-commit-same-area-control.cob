*>--- conformance-case
*> id: apply-commit-same-area-control
*> rules: [SR-12.4.6.4.3-11]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of apply-commit-same-area:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCSAMEAK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "apcsame1.dat"
               ORGANIZATION IS RELATIVE.
           SELECT G ASSIGN TO "apcsame2.dat"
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
           DISPLAY "CONTROL".
           STOP RUN.
