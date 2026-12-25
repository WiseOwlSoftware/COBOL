*>--- conformance-case
*> id: apply-commit-open-sharing-control
*> rules: [SR-14.9.27.3-7]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of
*> apply-commit-open-sharing:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCOPENS-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "apcopens.dat"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT F.
           CLOSE F.
           DISPLAY "OK"
           STOP RUN.
