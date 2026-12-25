*>--- conformance-case
*> id: g2023-apply-commit-based-record-item-control
*> rules: [SR-12.4.6.3.3-10]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of g2023-apply-commit-based-record-item:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338SADK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "PB3338SADK.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           APPLY COMMIT ON RELF.
       DATA DIVISION.
       FILE SECTION.
       FD RELF RECORD IS VARYING IN SIZE FROM 1 TO 10 DEPENDING ON WS-B.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 WS-B PIC 99.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
