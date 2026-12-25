*>--- conformance-case
*> id: g2023-apply-commit-file-section-item-control
*> rules: [SR-12.4.6.3.3-3]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of g2023-apply-commit-file-section-item:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338R3DK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338R3DK.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON WS-A.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-A PIC X(4).
       01 WS-B PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
