*>--- conformance-case
*> id: g2023-apply-commit-linage-item-in-file-section-control
*> rules: [SR-12.4.6.3.3-9]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3, A.4.11]
*> source-format: free
*>---
*> The control of g2023-apply-commit-linage-item-in-file-section:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338SAEK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338SAEK.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT AUX ASSIGN TO "pb3338au.dat".
       I-O-CONTROL.
           APPLY COMMIT ON RK.
       DATA DIVISION.
       FILE SECTION.
       FD RELF LINAGE IS LN LINES.
       01 RREC PIC X(10).
       FD AUX.
       01 LN PIC 99.
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
