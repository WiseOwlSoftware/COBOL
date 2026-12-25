*>--- conformance-case
*> id: g2023-apply-commit-based-file-status-control
*> rules: [SR-12.4.6.3.3-10]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of g2023-apply-commit-based-file-status:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338SABK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338SABK.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK
                FILE STATUS IS WS-B.
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-B PIC XX.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
