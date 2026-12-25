*>--- conformance-case
*> id: g2023-apply-commit-based-linage-item-control
*> rules: [SR-12.4.6.3.3-10]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3, A.4.11]
*> source-format: free
*>---
*> The control of g2023-apply-commit-based-linage-item:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338SACK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338SACK.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
       DATA DIVISION.
       FILE SECTION.
       FD RELF LINAGE IS WS-B LINES.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-B PIC 99 VALUE 20.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
